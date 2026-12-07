//! Pure rules for optional-step switches and non-bypassable human gates.
//!
//! Optional-step switches toggle only declared optional automatic steps and record a reason.
//! Bypassing an allowed human gate requires a distinct reasoned override by the assigned person.

use std::collections::BTreeMap;
use std::fmt;

/// The declared role and protection class of a workflow step.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StepKind {
    /// A declared optional automatic step that may be toggled on or off.
    OptionalAutomatic,
    /// A required automated check.
    RequiredCheck,
    /// A prerequisite setup step with no switch.
    Setup,
    /// A required human decision assigned to one named person.
    HumanDecision {
        /// The person assigned to this decision; only this person may override it.
        assignee: String,
        /// Whether this human gate permits a distinct reasoned override.
        allow_override: bool,
    },
}

/// Desired setting for an optional-step switch.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Switch {
    /// Enable the optional automatic step so it runs.
    On,
    /// Disable the optional automatic step so it is skipped.
    Off,
}

/// Current execution status of a step in a [`GatePlan`].
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StepStatus {
    /// The step is active and must run or wait for its decision.
    Active,
    /// A declared optional automatic step was toggled off with the recorded reason.
    Skipped(String),
    /// An allowed human decision gate was bypassed via a distinct reasoned override.
    Overridden {
        /// Assigned person who performed the override.
        actor: String,
        /// Non-blank reason recorded for bypassing the gate.
        reason: String,
    },
}

/// Errors returned when validating inputs or enforcing step-switch and human-gate rules.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum GateError {
    /// A step identifier was empty or whitespace-only.
    BlankStepId,
    /// An actor identifier was empty or whitespace-only.
    BlankActorId,
    /// A toggle or override reason was empty or whitespace-only.
    BlankReason,
    /// No steps were supplied when creating a gate plan.
    EmptyStepPlan,
    /// A step identifier appeared more than once in the declared plan.
    DuplicateStepId(String),
    /// The requested step identifier does not exist in the plan.
    UnknownStep(String),
    /// Someone other than the item owner attempted to switch or reclassify a step.
    NotItemOwner(String),
    /// An optional-step switch targeted a non-optional step.
    StepSwitchRefused(String),
    /// An attempt was made to mark a non-optional step as optional.
    CannotMarkOptional(String),
    /// A human-gate override targeted a non-human step.
    NotAHumanGate(String),
    /// Someone other than the assigned person attempted to override a human gate (step ID, actor).
    NotAssignedPerson(String, String),
    /// The human gate does not allow overrides.
    OverrideDisallowed(String),
    /// The human gate was already overridden.
    AlreadyOverridden(String),
}

impl fmt::Display for GateError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BlankStepId => f.write_str("step ID must not be blank"),
            Self::BlankActorId => f.write_str("actor ID must not be blank"),
            Self::BlankReason => f.write_str("reason must not be blank"),
            Self::EmptyStepPlan => f.write_str("at least one step must be declared"),
            Self::DuplicateStepId(id) => write!(f, "duplicate step ID '{id}'"),
            Self::UnknownStep(id) => write!(f, "unknown step ID '{id}'"),
            Self::NotItemOwner(actor) => write!(f, "actor '{actor}' is not the item owner"),
            Self::StepSwitchRefused(id) => write!(f, "step '{id}' cannot be toggled"),
            Self::CannotMarkOptional(id) => write!(f, "step '{id}' cannot be marked optional"),
            Self::NotAHumanGate(id) => write!(f, "step '{id}' is not a human gate"),
            Self::NotAssignedPerson(id, actor) => {
                write!(f, "'{actor}' is not assigned to human gate '{id}'")
            }
            Self::OverrideDisallowed(id) => write!(f, "human gate '{id}' does not allow override"),
            Self::AlreadyOverridden(id) => write!(f, "human gate '{id}' is already overridden"),
        }
    }
}

impl std::error::Error for GateError {}

type StepEntry = (StepKind, StepStatus);

fn non_blank(value: &str, err: GateError) -> Result<(), GateError> {
    if value.trim().is_empty() {
        return Err(err);
    }
    Ok(())
}

/// Deterministic step-switch and human-gate state for one workflow item.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct GatePlan {
    owner: String,
    steps: BTreeMap<String, StepEntry>,
}

impl GatePlan {
    /// Creates a gate plan from the item owner and a nonempty set of unique declared steps.
    pub fn new<S: Into<String>>(
        owner: impl Into<String>,
        steps: impl IntoIterator<Item = (S, StepKind)>,
    ) -> Result<Self, GateError> {
        let owner = owner.into();
        non_blank(&owner, GateError::BlankActorId)?;
        let mut map = BTreeMap::new();
        for (raw_id, kind) in steps {
            let id = raw_id.into();
            non_blank(&id, GateError::BlankStepId)?;
            if let StepKind::HumanDecision { assignee, .. } = &kind {
                non_blank(assignee, GateError::BlankActorId)?;
            }
            if map.contains_key(&id) {
                return Err(GateError::DuplicateStepId(id));
            }
            map.insert(id, (kind, StepStatus::Active));
        }
        if map.is_empty() {
            return Err(GateError::EmptyStepPlan);
        }
        Ok(Self { owner, steps: map })
    }

    /// Returns the item owner authorized to operate optional-step switches.
    #[must_use]
    pub fn owner(&self) -> &str {
        &self.owner
    }

    /// Returns the current status of the named step, if declared.
    #[must_use]
    pub fn status(&self, step_id: &str) -> Option<&StepStatus> {
        self.steps.get(step_id).map(|(_, status)| status)
    }

    fn owner_step_mut(&mut self, id: &str, actor: &str) -> Result<&mut StepEntry, GateError> {
        non_blank(id, GateError::BlankStepId)?;
        non_blank(actor, GateError::BlankActorId)?;
        if actor != self.owner {
            return Err(GateError::NotItemOwner(actor.into()));
        }
        self.steps
            .get_mut(id)
            .ok_or_else(|| GateError::UnknownStep(id.into()))
    }

    /// Switches a declared optional automatic step on or off, recording the reason.
    pub fn toggle(&mut self, id: &str, by: &str, sw: Switch, why: &str) -> Result<(), GateError> {
        non_blank(why, GateError::BlankReason)?;
        let (kind, status) = self.owner_step_mut(id, by)?;
        if !matches!(kind, StepKind::OptionalAutomatic) {
            return Err(GateError::StepSwitchRefused(id.into()));
        }
        *status = match sw {
            Switch::Off => StepStatus::Skipped(why.into()),
            Switch::On => StepStatus::Active,
        };
        Ok(())
    }

    /// Validates a request to mark a step optional, refusing all non-optional step kinds.
    pub fn mark_optional(&mut self, id: &str, actor: &str) -> Result<(), GateError> {
        let (kind, _) = self.owner_step_mut(id, actor)?;
        if !matches!(kind, StepKind::OptionalAutomatic) {
            return Err(GateError::CannotMarkOptional(id.into()));
        }
        Ok(())
    }

    /// Bypasses an allowed human gate via a distinct reasoned override by the assigned person.
    pub fn override_gate(&mut self, id: &str, actor: &str, why: &str) -> Result<(), GateError> {
        non_blank(id, GateError::BlankStepId)?;
        non_blank(actor, GateError::BlankActorId)?;
        non_blank(why, GateError::BlankReason)?;
        let Some((kind, status)) = self.steps.get_mut(id) else {
            return Err(GateError::UnknownStep(id.into()));
        };
        let StepKind::HumanDecision {
            assignee,
            allow_override,
        } = kind
        else {
            return Err(GateError::NotAHumanGate(id.into()));
        };
        if actor != assignee {
            return Err(GateError::NotAssignedPerson(id.into(), actor.into()));
        }
        if !*allow_override {
            return Err(GateError::OverrideDisallowed(id.into()));
        }
        if matches!(status, StepStatus::Overridden { .. }) {
            return Err(GateError::AlreadyOverridden(id.into()));
        }
        *status = StepStatus::Overridden {
            actor: actor.into(),
            reason: why.into(),
        };
        Ok(())
    }
}
