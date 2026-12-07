//! Pure versioned rule-change workflow, reconfirmation state, and check-result staleness.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

use crate::rule_locks::{ArtifactId, ContentHash, RuleLock, RuleLockError};

/// Errors returned when validating inputs or applying versioned rule-change transitions.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ChangeError {
    /// A changeable target identifier was empty or contained only whitespace.
    BlankTarget,
    /// No workflow-declared changeable targets were supplied.
    EmptyTargetSet,
    /// The actor opening a rule change was empty or contained only whitespace.
    BlankActor,
    /// The reason for opening a rule change was empty or contained only whitespace.
    BlankReason,
    /// A check result identifier was empty or contained only whitespace.
    BlankResultId,
    /// A check result recorded a rule version of zero.
    ZeroRuleVersion,
    /// The requested target is not declared changeable by the workflow.
    UndeclaredTarget(String),
    /// A rule change is already open and awaiting reconfirmation.
    ChangeAlreadyOpen,
    /// Reconfirmation was requested without an open rule change.
    NoPendingChange,
    /// A check result recorded a rule version newer than the active lock `(result, active)`.
    FutureResultVersion(u64, u64),
    /// Reconfirming the updated rule lock failed validation or version increment.
    Lock(RuleLockError),
}

impl fmt::Display for ChangeError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BlankTarget => f.write_str("target must not be blank"),
            Self::EmptyTargetSet => f.write_str("at least one changeable target is required"),
            Self::BlankActor => f.write_str("actor must not be blank"),
            Self::BlankReason => f.write_str("reason must not be blank"),
            Self::BlankResultId => f.write_str("result ID must not be blank"),
            Self::ZeroRuleVersion => f.write_str("check result version must be at least 1"),
            Self::UndeclaredTarget(t) => write!(f, "target '{t}' is not declared changeable"),
            Self::ChangeAlreadyOpen => f.write_str("rule change already open for reconfirmation"),
            Self::NoPendingChange => f.write_str("no rule change open for reconfirmation"),
            Self::FutureResultVersion(v, a) => write!(f, "result version {v} exceeds active {a}"),
            Self::Lock(err) => err.fmt(f),
        }
    }
}

impl std::error::Error for ChangeError {}

/// How existing parts should be handled after a rule change is reconfirmed.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReworkMode {
    /// Recheck existing parts against the newly confirmed rule version.
    Recheck,
    /// Rewrite existing parts under the newly confirmed rule version.
    Rewrite,
}

/// A reasoned rule change opened against a workflow-declared changeable target.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RuleChange {
    /// The active rule lock version when the change was opened.
    pub from_version: u64,
    /// The actor who opened the rule change.
    pub actor: String,
    /// The workflow-declared changeable target being edited.
    pub target: String,
    /// The non-blank reason explaining why the rule change was opened.
    pub reason: String,
}

/// Current confirmation state of a versioned rule set.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RuleState {
    /// Rules are confirmed at the active lock version.
    Confirmed,
    /// A reasoned rule change is open and work has returned for reconfirmation.
    AwaitingReconfirmation(RuleChange),
}

/// Audit record of one reconfirmed rule change and its rework mode for existing parts.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Reconfirmation {
    /// The reasoned rule change that triggered this reconfirmation.
    pub change: RuleChange,
    /// The newly confirmed rule lock snapshot produced by reconfirmation.
    pub lock: RuleLock,
    /// Whether existing parts should be rechecked or rewritten under the new rule version.
    pub rework_mode: ReworkMode,
}

/// Deterministic classification of check results against the active rule version.
#[must_use = "a staleness report must be checked"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct StalenessReport {
    /// The active rule lock version used to judge freshness.
    pub active_version: u64,
    /// Check results produced under the active rule version, mapped to their rule version.
    pub current: BTreeMap<String, u64>,
    /// Check results produced under an older rule version and marked stale.
    pub stale: BTreeMap<String, u64>,
}

/// Pure state machine for reasoned rule changes, reconfirmation, and result staleness.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VersionedRules {
    active_lock: RuleLock,
    changeable_targets: BTreeSet<String>,
    state: RuleState,
    history: Vec<Reconfirmation>,
}

impl VersionedRules {
    /// Creates versioned rule-change state from an active lock and workflow-declared targets.
    pub fn new(
        active_lock: RuleLock,
        targets: impl IntoIterator<Item = impl Into<String>>,
    ) -> Result<Self, ChangeError> {
        let f = |t| non_blank(t, ChangeError::BlankTarget);
        let set: BTreeSet<_> = targets.into_iter().map(f).collect::<Result<_, _>>()?;
        if set.is_empty() {
            return Err(ChangeError::EmptyTargetSet);
        }
        Ok(Self {
            active_lock,
            changeable_targets: set,
            state: RuleState::Confirmed,
            history: Vec::new(),
        })
    }

    /// Returns the currently active confirmed rule lock.
    #[must_use]
    pub fn active_lock(&self) -> &RuleLock {
        &self.active_lock
    }

    /// Returns the workflow-declared changeable targets in deterministic order.
    #[must_use]
    pub fn changeable_targets(&self) -> &BTreeSet<String> {
        &self.changeable_targets
    }

    /// Returns whether the rule set is confirmed or awaiting reconfirmation.
    #[must_use]
    pub fn state(&self) -> &RuleState {
        &self.state
    }

    /// Returns all reconfirmed rule changes recorded in chronological order.
    #[must_use]
    pub fn history(&self) -> &[Reconfirmation] {
        &self.history
    }

    /// Opens a reasoned rule change on a declared target, returning work for reconfirmation.
    pub fn open_change(&mut self, by: &str, t: &str, why: &str) -> Result<RuleChange, ChangeError> {
        let actor = non_blank(by, ChangeError::BlankActor)?;
        let target = non_blank(t, ChangeError::BlankTarget)?;
        let reason = non_blank(why, ChangeError::BlankReason)?;
        if !self.changeable_targets.contains(&target) {
            return Err(ChangeError::UndeclaredTarget(target));
        }
        if self.state != RuleState::Confirmed {
            return Err(ChangeError::ChangeAlreadyOpen);
        }
        let change = RuleChange {
            from_version: self.active_lock.version(),
            actor,
            target,
            reason,
        };
        self.state = RuleState::AwaitingReconfirmation(change.clone());
        Ok(change)
    }

    /// Reconfirms an open rule change, bumping the lock version and recording the rework mode.
    pub fn reconfirm(
        &mut self,
        actor: &str,
        at: &str,
        artifacts: BTreeMap<ArtifactId, ContentHash>,
        rework_mode: ReworkMode,
    ) -> Result<Reconfirmation, ChangeError> {
        let RuleState::AwaitingReconfirmation(change) = &self.state else {
            return Err(ChangeError::NoPendingChange);
        };
        let prev = Some(&self.active_lock);
        let lock = RuleLock::confirm(prev, actor, at, artifacts).map_err(ChangeError::Lock)?;
        let rec = Reconfirmation {
            change: change.clone(),
            lock: lock.clone(),
            rework_mode,
        };
        (self.active_lock, self.state) = (lock, RuleState::Confirmed);
        self.history.push(rec.clone());
        Ok(rec)
    }

    /// Classifies check results against the active rule version, marking older ones stale.
    pub fn mark_stale(&self, res: &BTreeMap<String, u64>) -> Result<StalenessReport, ChangeError> {
        let active = self.active_lock.version();
        let (mut current, mut stale) = (BTreeMap::new(), BTreeMap::new());
        for (id, &ver) in res {
            let id = non_blank(id, ChangeError::BlankResultId)?;
            if ver == 0 {
                return Err(ChangeError::ZeroRuleVersion);
            }
            if ver > active {
                return Err(ChangeError::FutureResultVersion(ver, active));
            }
            if ver < active {
                stale.insert(id, ver);
            } else {
                current.insert(id, ver);
            }
        }
        Ok(StalenessReport {
            active_version: active,
            current,
            stale,
        })
    }
}

fn non_blank(raw: impl Into<String>, err: ChangeError) -> Result<String, ChangeError> {
    let value = raw.into();
    (!value.trim().is_empty()).then_some(value).ok_or(err)
}
