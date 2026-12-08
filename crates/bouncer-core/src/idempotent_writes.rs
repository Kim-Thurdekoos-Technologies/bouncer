//! Pure idempotent write-key evaluation for state-changing commands.

use std::collections::BTreeMap;
use std::fmt;

/// Errors returned when validating a retry key.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RetryKeyError {
    /// The retry key was empty or contained only whitespace.
    Blank,
    /// The retry key contained whitespace or control characters.
    InvalidCharacter,
}

impl fmt::Display for RetryKeyError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Blank => "retry key must not be blank",
            Self::InvalidCharacter => "retry key must not contain whitespace or control characters",
        })
    }
}

impl std::error::Error for RetryKeyError {}

/// A validated, non-blank retry key identifying one logical state-changing command.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct RetryKey(String);

impl RetryKey {
    /// Creates a retry key, rejecting blank keys and keys with whitespace or control characters.
    pub fn new(raw: impl Into<String>) -> Result<Self, RetryKeyError> {
        let value = raw.into();
        if value.trim().is_empty() {
            return Err(RetryKeyError::Blank);
        }
        if value.chars().any(is_disallowed_char) {
            return Err(RetryKeyError::InvalidCharacter);
        }
        Ok(Self(value))
    }

    /// Returns the retry key as a string slice.
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for RetryKey {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// A committed write recorded for one retry key: its exact payload and original outcome.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RecordedWrite<P, O> {
    /// The exact command payload committed under this retry key.
    pub payload: P,
    /// The original outcome returned when the command was first committed.
    pub outcome: O,
}

impl<P: PartialEq, O> RecordedWrite<P, O> {
    /// Returns `true` when `payload` exactly matches the recorded command payload.
    #[must_use]
    pub fn matches_payload(&self, payload: &P) -> bool {
        self.payload == *payload
    }
}

/// The successful evaluation result of a state-changing command with a retry key.
#[must_use = "a write evaluation outcome must be handled"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum WriteOutcome<O> {
    /// The command ran for the first time, updated state, and consumed its retry key.
    Applied(O),
    /// An identical command with the same retry key was already committed; state was not changed.
    Replayed(O),
}

impl<O> WriteOutcome<O> {
    /// Returns `true` when this outcome came from replaying a committed retry key.
    #[must_use]
    pub fn is_replay(&self) -> bool {
        matches!(self, Self::Replayed(_))
    }

    /// Returns a reference to the command outcome value.
    #[must_use]
    pub fn outcome(&self) -> &O {
        match self {
            Self::Applied(outcome) | Self::Replayed(outcome) => outcome,
        }
    }
}

/// Refusals returned when an idempotent write cannot be applied or replayed without mutation.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum WriteRefusal<R> {
    /// The supplied retry key failed deterministic validation.
    InvalidRetryKey(RetryKeyError),
    /// The retry key was already committed for a different command payload.
    ConflictingRetryKey(RetryKey),
    /// The command transition itself refused the write; the retry key was not consumed.
    CommandRefused(R),
}

impl<R: fmt::Display> fmt::Display for WriteRefusal<R> {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let conflict = "was already used with a different payload";
        match self {
            Self::InvalidRetryKey(e) => write!(f, "invalid retry key: {e}"),
            Self::ConflictingRetryKey(k) => write!(f, "retry key '{k}' {conflict}"),
            Self::CommandRefused(r) => write!(f, "command refused: {r}"),
        }
    }
}

impl<R: fmt::Debug + fmt::Display> std::error::Error for WriteRefusal<R> {}

/// Pure, deterministically ordered ledger of committed idempotent writes.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct WriteLedger<P, O>(BTreeMap<RetryKey, RecordedWrite<P, O>>);

impl<P, O> Default for WriteLedger<P, O> {
    fn default() -> Self {
        Self::new()
    }
}

impl<P, O> WriteLedger<P, O> {
    /// Creates an empty idempotent write ledger.
    #[must_use]
    pub fn new() -> Self {
        Self(BTreeMap::new())
    }

    /// Restores a write ledger from previously persisted retry-key records.
    #[must_use]
    pub fn from_records(records: BTreeMap<RetryKey, RecordedWrite<P, O>>) -> Self {
        Self(records)
    }

    /// Returns the committed write recorded for `key`, if any.
    #[must_use]
    pub fn get(&self, key: &RetryKey) -> Option<&RecordedWrite<P, O>> {
        self.0.get(key)
    }

    /// Returns all committed write records in deterministic key order.
    #[must_use]
    pub fn records(&self) -> &BTreeMap<RetryKey, RecordedWrite<P, O>> {
        &self.0
    }

    /// Returns the number of committed retry keys in this ledger.
    #[must_use]
    pub fn len(&self) -> usize {
        self.0.len()
    }

    /// Returns `true` when no retry keys have been committed yet.
    #[must_use]
    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }

    /// Evaluates `payload` under `retry_key`: replays identical writes, refuses payload conflicts,
    /// and leaves `state` and `retry_key` untouched when `transition` refuses.
    pub fn evaluate<S, R>(
        &mut self,
        state: &mut S,
        retry_key: impl Into<String>,
        payload: P,
        transition: impl FnOnce(&S, &P) -> Result<(S, O), R>,
    ) -> Result<WriteOutcome<O>, WriteRefusal<R>>
    where
        P: PartialEq,
        O: Clone,
    {
        let key = RetryKey::new(retry_key).map_err(WriteRefusal::InvalidRetryKey)?;
        if let Some(existing) = self.0.get(&key) {
            if existing.matches_payload(&payload) {
                return Ok(WriteOutcome::Replayed(existing.outcome.clone()));
            }
            return Err(WriteRefusal::ConflictingRetryKey(key));
        }
        let (next, out) = transition(state, &payload).map_err(WriteRefusal::CommandRefused)?;
        *state = next;
        self.record_committed(key, payload, out.clone());
        Ok(WriteOutcome::Applied(out))
    }

    fn record_committed(&mut self, key: RetryKey, payload: P, outcome: O) {
        self.0.insert(key, RecordedWrite { payload, outcome });
    }
}

fn is_disallowed_char(ch: char) -> bool {
    ch.is_whitespace() || ch.is_control()
}
