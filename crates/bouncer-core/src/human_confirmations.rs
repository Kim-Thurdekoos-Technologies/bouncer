//! Pure verdict check for hash-bound human confirmations.
//!
//! Clears only when every required confirmation has a tick bound to the current artifact hash,
//! and blocks otherwise while separating missing confirmations from stale ones.

use std::collections::BTreeSet;
use std::fmt;

/// Errors returned when constructing invalid inputs for a human-confirmation check.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ConfirmationInputError {
    /// A confirmation identifier was empty or contained only whitespace.
    BlankConfirmationId,
    /// An actor identifier was empty or contained only whitespace.
    BlankActor,
    /// A timestamp input was empty or contained only whitespace.
    BlankTimestamp,
    /// An artifact content hash was empty or contained only whitespace.
    BlankContentHash,
    /// No required confirmation identifiers were provided.
    EmptyRequiredSet,
}

impl fmt::Display for ConfirmationInputError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::BlankConfirmationId => "confirmation ID must not be blank",
            Self::BlankActor => "actor must not be blank",
            Self::BlankTimestamp => "timestamp input must not be blank",
            Self::BlankContentHash => "content hash must not be blank",
            Self::EmptyRequiredSet => "at least one required confirmation ID must be supplied",
        })
    }
}

impl std::error::Error for ConfirmationInputError {}

fn require_non_blank(
    raw: impl Into<String>,
    err: ConfirmationInputError,
) -> Result<String, ConfirmationInputError> {
    let value = raw.into();
    if value.trim().is_empty() {
        return Err(err);
    }
    Ok(value)
}

/// A non-blank identifier for one required or recorded human confirmation.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ConfirmationId(String);

impl ConfirmationId {
    /// Creates a confirmation identifier, rejecting empty or whitespace-only text.
    pub fn new(raw: impl Into<String>) -> Result<Self, ConfirmationInputError> {
        require_non_blank(raw, ConfirmationInputError::BlankConfirmationId).map(Self)
    }

    /// Returns the identifier as a string slice.
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for ConfirmationId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// A non-blank content hash identifying the exact artifact bytes under confirmation.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ContentHash(String);

impl ContentHash {
    /// Creates a content hash value, rejecting empty or whitespace-only text.
    pub fn new(raw: impl Into<String>) -> Result<Self, ConfirmationInputError> {
        require_non_blank(raw, ConfirmationInputError::BlankContentHash).map(Self)
    }

    /// Returns the content hash as a string slice.
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for ContentHash {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// One recorded human confirmation tick bound to an exact artifact content hash.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ConfirmationTick {
    confirmation_id: ConfirmationId,
    actor: String,
    recorded_at: String,
    artifact_hash: ContentHash,
}

impl ConfirmationTick {
    /// Creates a recorded confirmation tick, rejecting blank actor or timestamp inputs.
    pub fn new(
        confirmation_id: ConfirmationId,
        actor: impl Into<String>,
        recorded_at: impl Into<String>,
        artifact_hash: ContentHash,
    ) -> Result<Self, ConfirmationInputError> {
        let actor = require_non_blank(actor, ConfirmationInputError::BlankActor)?;
        let recorded_at = require_non_blank(recorded_at, ConfirmationInputError::BlankTimestamp)?;
        Ok(Self {
            confirmation_id,
            actor,
            recorded_at,
            artifact_hash,
        })
    }

    /// Returns the identifier of the confirmation recorded by this tick.
    #[must_use]
    pub fn confirmation_id(&self) -> &ConfirmationId {
        &self.confirmation_id
    }

    /// Returns the actor who recorded the confirmation.
    #[must_use]
    pub fn actor(&self) -> &str {
        &self.actor
    }

    /// Returns the caller-supplied timestamp input for the confirmation.
    #[must_use]
    pub fn recorded_at(&self) -> &str {
        &self.recorded_at
    }

    /// Returns the artifact content hash this confirmation is bound to.
    #[must_use]
    pub fn artifact_hash(&self) -> &ContentHash {
        &self.artifact_hash
    }
}

/// The deterministic gate verdict for a set of required human confirmations.
#[must_use = "a gate verdict must be checked"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ConfirmationVerdict {
    /// Every required confirmation has a recorded tick bound to the current artifact hash.
    Clear,
    /// At least one required confirmation is missing or only recorded for another artifact hash.
    Blocked {
        /// Required confirmation IDs with no recorded tick.
        missing: BTreeSet<ConfirmationId>,
        /// Required confirmation IDs with prior ticks none of which match the current hash.
        stale: BTreeSet<ConfirmationId>,
    },
}

/// A nonempty, deterministically ordered set of required human confirmation identifiers.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RequiredConfirmations(BTreeSet<ConfirmationId>);

impl RequiredConfirmations {
    /// Builds a required set from an iterator of identifiers, rejecting an empty set.
    pub fn new(
        ids: impl IntoIterator<Item = ConfirmationId>,
    ) -> Result<Self, ConfirmationInputError> {
        let set: BTreeSet<ConfirmationId> = ids.into_iter().collect();
        if set.is_empty() {
            return Err(ConfirmationInputError::EmptyRequiredSet);
        }
        Ok(Self(set))
    }

    /// Returns the required confirmation identifiers in deterministic order.
    #[must_use]
    pub fn ids(&self) -> &BTreeSet<ConfirmationId> {
        &self.0
    }

    /// Judges recorded confirmation ticks against this required set and the current artifact hash.
    ///
    /// Clears only when every required ID has a tick bound to `current_hash`. Required IDs with no
    /// tick are reported in `missing`; those with only other hashes are reported in `stale`.
    /// Ticks for IDs outside this required set are ignored.
    ///
    /// ```
    /// use bouncer_core::human_confirmations::{
    ///     ConfirmationId, ConfirmationInputError, ConfirmationTick, ConfirmationVerdict, ContentHash,
    ///     RequiredConfirmations,
    /// };
    ///
    /// let a = ConfirmationId::new("check_a")?;
    /// let h1 = ContentHash::new("sha256:rev1")?;
    /// let req = RequiredConfirmations::new([a.clone()])?;
    /// let tick = ConfirmationTick::new(a, "owner_a", "2026-12-07T10:00:00Z", h1.clone())?;
    /// assert_eq!(req.judge(&h1, &[tick]), ConfirmationVerdict::Clear);
    /// # Ok::<(), ConfirmationInputError>(())
    /// ```
    pub fn judge(
        &self,
        current_hash: &ContentHash,
        ticks: &[ConfirmationTick],
    ) -> ConfirmationVerdict {
        let (mut missing, mut stale) = (BTreeSet::new(), BTreeSet::new());
        for id in &self.0 {
            let mut matching = ticks
                .iter()
                .filter(|t| t.confirmation_id() == id)
                .peekable();
            if matching.peek().is_none() {
                missing.insert(id.clone());
            } else if !matching.any(|t| t.artifact_hash() == current_hash) {
                stale.insert(id.clone());
            }
        }
        if missing.is_empty() && stale.is_empty() {
            ConfirmationVerdict::Clear
        } else {
            ConfirmationVerdict::Blocked { missing, stale }
        }
    }
}
