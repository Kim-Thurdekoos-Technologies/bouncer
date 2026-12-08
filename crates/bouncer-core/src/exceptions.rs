//! Pure rules for reasoned exceptions, send-back, post-repair retry, and hash-bound findings.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

/// Errors returned when validating inputs or refusing invalid exception and recovery actions.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ExceptionError {
    /// A required text input was empty or contained only whitespace (field name).
    BlankInput(&'static str),
    /// A blocked check supplied no open finding keys.
    EmptyFindings,
    /// Someone other than the authorized owner attempted an action.
    UnauthorizedActor(String),
    /// An action was attempted when the check was not currently blocked.
    NotBlocked,
    /// The check policy does not permit a go-on exception.
    GoOnDisallowed,
    /// The requested send-back stage is not allowed by the check policy.
    DisallowedStage(String),
    /// The named finding is not part of the active block.
    UnknownFinding(String),
    /// The named finding is already accepted for the current content hash.
    AlreadyAccepted(String),
}

impl fmt::Display for ExceptionError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BlankInput(field) => write!(f, "{field} must not be blank"),
            Self::EmptyFindings => f.write_str("at least one finding key is required"),
            Self::UnauthorizedActor(actor) => write!(f, "actor '{actor}' is not authorized"),
            Self::NotBlocked => f.write_str("check is not blocked"),
            Self::GoOnDisallowed => f.write_str("go-on is not allowed"),
            Self::DisallowedStage(stage) => write!(f, "stage '{stage}' is not allowed"),
            Self::UnknownFinding(key) => write!(f, "unknown finding '{key}'"),
            Self::AlreadyAccepted(key) => write!(f, "finding '{key}' is already accepted"),
        }
    }
}

impl std::error::Error for ExceptionError {}

/// A reasoned exception bound to an exact content hash.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HashBoundException {
    /// Authorized actor who recorded the exception.
    pub actor: String,
    /// Non-blank reason recorded for the exception.
    pub reason: String,
    /// Exact content hash this exception is bound to.
    pub content_hash: String,
}

/// Deterministic state and outcome of a check under exception and recovery control.
#[must_use = "a check block status must be inspected"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BlockStatus {
    /// No check block is active.
    Unblocked,
    /// The check is blocked with open findings for the current content hash.
    Blocked {
        /// Exact content hash currently under check.
        hash: String,
        /// Open findings that still keep the check blocked.
        open: BTreeSet<String>,
        /// Findings already accepted for the current content hash.
        accepted: BTreeMap<String, HashBoundException>,
    },
    /// Every finding on the block was accepted for `(content_hash, accepted)`.
    ClearedByFindings(String, BTreeMap<String, HashBoundException>),
    /// An eligible hash-bound go-on exception cleared the block.
    ClearedByGoOn(HashBoundException),
    /// Work was sent back to an allowed earlier stage (`actor`, `target_stage`, `reason`).
    SentBack(String, String, String),
    /// Work was released for a post-repair retry by the named actor without a reason.
    Retried(String),
}

/// Pure per-check exception and recovery controller with hash-bound expiry.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ExceptionGate {
    owner: String,
    allow_go_on: bool,
    send_back_stages: BTreeSet<String>,
    findings: BTreeSet<String>,
    status: BlockStatus,
}

impl ExceptionGate {
    /// Creates an unblocked gate for `owner`, `allow_go_on`, and allowed send-back `stages`.
    pub fn new(owner: &str, allow_go_on: bool, stages: &[&str]) -> Result<Self, ExceptionError> {
        let owner = non_blank(owner, "actor")?;
        let mut send_back_stages = BTreeSet::new();
        for stage in stages {
            send_back_stages.insert(non_blank(stage, "stage")?);
        }
        Ok(Self {
            owner,
            allow_go_on,
            send_back_stages,
            findings: BTreeSet::new(),
            status: BlockStatus::Unblocked,
        })
    }

    /// Returns the current deterministic status of this check.
    #[must_use]
    pub fn status(&self) -> &BlockStatus {
        &self.status
    }

    /// Places the check into a blocked state for `hash` and nonempty `findings`.
    pub fn block(&mut self, hash: &str, findings: BTreeSet<String>) -> Result<(), ExceptionError> {
        let hash = non_blank(hash, "content hash")?;
        if findings.is_empty() {
            return Err(ExceptionError::EmptyFindings);
        }
        if findings.iter().any(|k| k.trim().is_empty()) {
            return Err(ExceptionError::BlankInput("finding key"));
        }
        self.findings.clone_from(&findings);
        self.status = blocked(hash, findings);
        Ok(())
    }

    /// Updates the underlying content hash, expiring hash-bound exceptions if it changed.
    pub fn update_content_hash(&mut self, hash: &str) -> Result<(), ExceptionError> {
        let hash = non_blank(hash, "content hash")?;
        let cur = match &self.status {
            BlockStatus::Blocked { hash, .. } | BlockStatus::ClearedByFindings(hash, _) => {
                Some(hash.as_str())
            }
            BlockStatus::ClearedByGoOn(r) => Some(r.content_hash.as_str()),
            BlockStatus::Unblocked | BlockStatus::SentBack(..) | BlockStatus::Retried(_) => None,
        };
        if cur.is_some_and(|c| c != hash) {
            self.status = blocked(hash, self.findings.clone());
        }
        Ok(())
    }

    /// Accepts one open finding with a non-blank reason bound to the current content hash.
    pub fn accept_finding(&mut self, by: &str, key: &str, why: &str) -> Result<(), ExceptionError> {
        let (key, reason) = (non_blank(key, "finding key")?, non_blank(why, "reason")?);
        let (actor, hash) = self.auth_blocked(by)?;
        if !self.findings.contains(&key) {
            return Err(ExceptionError::UnknownFinding(key));
        }
        if let BlockStatus::Blocked { open, accepted, .. } = &mut self.status {
            if !open.remove(&key) {
                return Err(ExceptionError::AlreadyAccepted(key));
            }
            accepted.insert(key, make_exc(actor, reason, hash.clone()));
            if open.is_empty() {
                self.status = BlockStatus::ClearedByFindings(hash, std::mem::take(accepted));
            }
        }
        Ok(())
    }

    /// Applies an eligible hash-bound go-on exception with a non-blank reason.
    pub fn go_on(&mut self, by: &str, why: &str) -> Result<(), ExceptionError> {
        let reason = non_blank(why, "reason")?;
        let (actor, hash) = self.auth_blocked(by)?;
        if !self.allow_go_on {
            return Err(ExceptionError::GoOnDisallowed);
        }
        self.status = BlockStatus::ClearedByGoOn(make_exc(actor, reason, hash));
        Ok(())
    }

    /// Sends a blocked check back to an allowed earlier stage with a non-blank reason.
    pub fn send_back(&mut self, by: &str, stage: &str, why: &str) -> Result<(), ExceptionError> {
        let (stage, reason) = (non_blank(stage, "stage")?, non_blank(why, "reason")?);
        let (actor, _) = self.auth_blocked(by)?;
        if !self.send_back_stages.contains(&stage) {
            return Err(ExceptionError::DisallowedStage(stage));
        }
        self.status = BlockStatus::SentBack(actor, stage, reason);
        Ok(())
    }

    /// Releases a blocked check for a post-repair retry without a reason.
    pub fn retry(&mut self, by: &str) -> Result<(), ExceptionError> {
        let (actor, _) = self.auth_blocked(by)?;
        self.status = BlockStatus::Retried(actor);
        Ok(())
    }

    fn auth_blocked(&self, actor: &str) -> Result<(String, String), ExceptionError> {
        let actor = non_blank(actor, "actor")?;
        if actor != self.owner {
            return Err(ExceptionError::UnauthorizedActor(actor));
        }
        let BlockStatus::Blocked { hash, .. } = &self.status else {
            return Err(ExceptionError::NotBlocked);
        };
        Ok((actor, hash.clone()))
    }
}

fn blocked(hash: String, open: BTreeSet<String>) -> BlockStatus {
    BlockStatus::Blocked {
        hash,
        open,
        accepted: BTreeMap::new(),
    }
}

fn make_exc(actor: String, reason: String, content_hash: String) -> HashBoundException {
    HashBoundException {
        actor,
        reason,
        content_hash,
    }
}

fn non_blank(raw: &str, field: &'static str) -> Result<String, ExceptionError> {
    (!raw.trim().is_empty())
        .then(|| raw.to_owned())
        .ok_or(ExceptionError::BlankInput(field))
}
