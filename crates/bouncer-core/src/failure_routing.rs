//! Pure failure routing and consecutive-repeat stop rules for workflow checks.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

/// Errors returned when constructing invalid inputs for failure routing.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FailureRoutingError {
    /// A part identifier was empty or contained only whitespace.
    BlankPartId,
    /// A rework stage identifier was empty or contained only whitespace.
    BlankStageId,
    /// A clearing owner identifier was empty or contained only whitespace.
    BlankOwner,
    /// A finding key was empty or contained only whitespace.
    BlankFindingKey,
    /// A clearing action was empty or contained only whitespace.
    BlankClearingAction,
    /// A failed check supplied no actionable finding keys.
    EmptyFindings,
    /// A routing policy supplied no clearing actions.
    EmptyClearingActions,
}

impl fmt::Display for FailureRoutingError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BlankPartId => f.write_str("part ID must not be blank"),
            Self::BlankStageId => f.write_str("rework stage must not be blank"),
            Self::BlankOwner => f.write_str("owner must not be blank"),
            Self::BlankFindingKey => f.write_str("finding key must not be blank"),
            Self::BlankClearingAction => f.write_str("clearing action must not be blank"),
            Self::EmptyFindings => f.write_str("at least one finding key is required"),
            Self::EmptyClearingActions => f.write_str("at least one clearing action is required"),
        }
    }
}

impl std::error::Error for FailureRoutingError {}

/// The reported outcome of one check run against a part.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CheckOutcome {
    /// The check passed with no open findings.
    Passed,
    /// The check failed with workflow-supplied actionable finding keys.
    Failed(BTreeSet<String>),
}

/// Validated failure-routing policy for one check.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FailureRoutingPolicy {
    rework_stage: Option<String>,
    owner: String,
    clearing_actions: BTreeSet<String>,
}

impl FailureRoutingPolicy {
    /// Builds a repeatable-check policy returning to `rework_stage` on first failure.
    pub fn repeatable(
        rework_stage: impl Into<String>,
        owner: impl Into<String>,
        clearing_actions: impl IntoIterator<Item = impl Into<String>>,
    ) -> Result<Self, FailureRoutingError> {
        let stage = non_blank(rework_stage, FailureRoutingError::BlankStageId)?;
        Self::build(Some(stage), owner, clearing_actions)
    }

    /// Builds an immediate-stop policy that holds on the very first failure.
    pub fn immediate_stop(
        owner: impl Into<String>,
        clearing_actions: impl IntoIterator<Item = impl Into<String>>,
    ) -> Result<Self, FailureRoutingError> {
        Self::build(None, owner, clearing_actions)
    }

    fn build(
        rework_stage: Option<String>,
        owner: impl Into<String>,
        actions: impl IntoIterator<Item = impl Into<String>>,
    ) -> Result<Self, FailureRoutingError> {
        let owner = non_blank(owner, FailureRoutingError::BlankOwner)?;
        let clearing_actions = actions
            .into_iter()
            .map(|act| non_blank(act, FailureRoutingError::BlankClearingAction))
            .collect::<Result<BTreeSet<_>, _>>()?;
        if clearing_actions.is_empty() {
            return Err(FailureRoutingError::EmptyClearingActions);
        }
        Ok(Self {
            rework_stage,
            owner,
            clearing_actions,
        })
    }

    /// Returns the configured rework stage, or `None` for an immediate-stop policy.
    #[must_use]
    pub fn rework_stage(&self) -> Option<&str> {
        self.rework_stage.as_deref()
    }

    /// Returns the named owner responsible when a part is held.
    #[must_use]
    pub fn owner(&self) -> &str {
        &self.owner
    }

    /// Returns the deterministically ordered clearing actions offered when a part is held.
    #[must_use]
    pub fn clearing_actions(&self) -> &BTreeSet<String> {
        &self.clearing_actions
    }
}

/// Why a failed check held the affected part for a named owner.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum HoldReason {
    /// One or more workflow-supplied finding keys recurred on the immediately following run.
    RepeatedFindings(BTreeSet<String>),
    /// The check policy demands an immediate stop on the first failure.
    ImmediateStop,
}

/// The deterministic routing decision for one check run on a part.
#[must_use = "a routing decision must be handled"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RoutingDecision {
    /// The check passed and consecutive-failure memory for this part is clear.
    Clear,
    /// A first actionable failure on a repeatable check returns the part for rework.
    Return {
        /// Affected part returned to its configured rework stage.
        part: String,
        /// Configured rework stage to redo.
        rework_stage: String,
        /// Workflow-supplied finding keys reported on this failing run.
        findings: BTreeSet<String>,
    },
    /// The part is held for a named owner with structured clearing actions.
    Hold {
        /// Affected part held by the check.
        part: String,
        /// Named owner responsible for clearing the hold.
        owner: String,
        /// Deterministically ordered clearing actions offered to the owner.
        clearing_actions: BTreeSet<String>,
        /// All workflow-supplied finding keys reported on this failing run.
        findings: BTreeSet<String>,
        /// Whether the hold came from consecutive repeat findings or an immediate stop.
        reason: HoldReason,
    },
}

/// Pure per-check failure router with deterministic per-part consecutive-failure memory.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FailureRouter {
    policy: FailureRoutingPolicy,
    last_failures: BTreeMap<String, BTreeSet<String>>,
}

impl FailureRouter {
    /// Creates a failure router with empty consecutive-failure memory.
    #[must_use]
    pub fn new(policy: FailureRoutingPolicy) -> Self {
        Self {
            policy,
            last_failures: BTreeMap::new(),
        }
    }

    /// Returns the finding keys remembered from the immediately preceding failure for `part`.
    #[must_use]
    pub fn previous_findings(&self, part: &str) -> Option<&BTreeSet<String>> {
        self.last_failures.get(part)
    }

    /// Routes one check outcome for `part` and updates consecutive-failure memory.
    pub fn route(
        &mut self,
        part: impl Into<String>,
        outcome: CheckOutcome,
    ) -> Result<RoutingDecision, FailureRoutingError> {
        let part = non_blank(part, FailureRoutingError::BlankPartId)?;
        let CheckOutcome::Failed(findings) = outcome else {
            self.last_failures.remove(&part);
            return Ok(RoutingDecision::Clear);
        };
        if findings.is_empty() {
            return Err(FailureRoutingError::EmptyFindings);
        }
        if findings.iter().any(|key| is_blank(key)) {
            return Err(FailureRoutingError::BlankFindingKey);
        }
        let Some(stage) = self.policy.rework_stage.as_deref() else {
            return Ok(self.hold(part, findings, HoldReason::ImmediateStop));
        };
        let prev = self.last_failures.insert(part.clone(), findings.clone());
        let repeated = repeated_keys(prev.as_ref(), &findings);
        if repeated.is_empty() {
            Ok(RoutingDecision::Return {
                part,
                rework_stage: stage.to_owned(),
                findings,
            })
        } else {
            Ok(self.hold(part, findings, HoldReason::RepeatedFindings(repeated)))
        }
    }

    fn hold(&self, part: String, f: BTreeSet<String>, reason: HoldReason) -> RoutingDecision {
        RoutingDecision::Hold {
            part,
            owner: self.policy.owner.clone(),
            clearing_actions: self.policy.clearing_actions.clone(),
            findings: f,
            reason,
        }
    }
}

fn repeated_keys(prev: Option<&BTreeSet<String>>, cur: &BTreeSet<String>) -> BTreeSet<String> {
    prev.into_iter()
        .flatten()
        .filter(|k| cur.contains(*k))
        .cloned()
        .collect()
}

fn is_blank(raw: &str) -> bool {
    raw.trim().is_empty()
}

fn non_blank(s: impl Into<String>, e: FailureRoutingError) -> Result<String, FailureRoutingError> {
    let value = s.into();
    if is_blank(&value) {
        return Err(e);
    }
    Ok(value)
}
