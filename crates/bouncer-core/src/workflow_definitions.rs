//! Pure versioned workflow definitions, deterministic validation, and permanent version pinning.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

/// Errors returned when validating workflow definitions, publishing revisions, or pinning items.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum WorkflowError {
    /// A required identifier or metadata field was empty or whitespace-only.
    BlankField(&'static str),
    /// Workflow revision number was zero.
    ZeroVersion,
    /// Workflow defined no stages.
    EmptyStages,
    /// Stage at the given zero-based index had a missing or blank name.
    MissingStageName(usize),
    /// Two stages in the same workflow shared a name.
    DuplicateStageName(String),
    /// Named stage defined no steps.
    EmptyStageSteps(String),
    /// Two steps in the same workflow shared an ID.
    DuplicateStepId(String),
    /// Named stage contained duplicate transition choices (stage, choice).
    DuplicateTransitionChoice(String, String),
    /// Transition in the named stage targeted an undeclared stage (stage, target).
    UnknownTransitionTarget(String, String),
    /// Published revision did not exceed the latest version (workflow, version, latest).
    NonMonotonicVersion(String, u64, u64),
    /// No published revisions exist for the requested workflow name.
    UnknownWorkflow(String),
    /// Item identifier was already permanently pinned to a workflow revision.
    ItemAlreadyPinned(String),
}

impl fmt::Display for WorkflowError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        use WorkflowError as E;
        match self {
            E::BlankField(field) => write!(f, "{field} must not be blank"),
            E::ZeroVersion => f.write_str("workflow version must be >= 1"),
            E::EmptyStages => f.write_str("workflow has no stages"),
            E::MissingStageName(i) => write!(f, "stage {i} name must not be blank"),
            E::DuplicateStageName(s) => write!(f, "duplicate stage name '{s}'"),
            E::EmptyStageSteps(s) => write!(f, "stage '{s}' has no steps"),
            E::DuplicateStepId(id) => write!(f, "duplicate step ID '{id}'"),
            E::DuplicateTransitionChoice(s, c) => write!(f, "duplicate choice '{c}' in '{s}'"),
            E::UnknownTransitionTarget(s, t) => write!(f, "unknown target '{t}' in '{s}'"),
            E::NonMonotonicVersion(w, v, l) => write!(f, "workflow '{w}' v{v} <= v{l}"),
            E::UnknownWorkflow(w) => write!(f, "unknown workflow '{w}'"),
            E::ItemAlreadyPinned(id) => write!(f, "item '{id}' is already pinned"),
        }
    }
}

impl std::error::Error for WorkflowError {}

/// Execution class of one step inside a stage.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub enum StepMark {
    /// Prerequisite setup step that runs without an optional switch.
    Setup,
    /// Mandatory step that must complete for its stage.
    Required,
    /// Optional step that may be enabled or skipped per item.
    Optional,
}

/// One allowed choice leaving a stage and its destination stage (or `None` to complete).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Transition {
    /// Non-blank choice label offered at this stage.
    pub choice: String,
    /// Target stage in this workflow revision, or `None` when this choice completes the run.
    pub target: Option<String>,
}

/// One unit of work declared inside a stage.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Step {
    /// Unique non-blank step identifier across the entire workflow.
    pub id: String,
    /// Whether this step is setup, required, or optional.
    pub mark: StepMark,
    /// Non-blank actor responsible for performing this step.
    pub actor: String,
    /// Non-blank purpose metadata explaining why this step exists.
    pub purpose: String,
}

/// One ordered phase in a workflow definition.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Stage {
    /// Unique non-blank stage name within the workflow.
    pub name: String,
    /// Ordered non-empty list of steps executed in this stage.
    pub steps: Vec<Step>,
    /// Ordered list of outgoing choice transitions from this stage.
    pub transitions: Vec<Transition>,
}

/// A validated, immutable workflow revision with ordered stages, steps, and transitions.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct WorkflowDefinition {
    name: String,
    version: u64,
    stages: Vec<Stage>,
}

impl WorkflowDefinition {
    /// Validates and loads an immutable workflow revision from plain values.
    pub fn load(name: &str, ver: u64, stages: Vec<Stage>) -> Result<Self, WorkflowError> {
        use WorkflowError as E;
        non_blank(name, "workflow name")?;
        ensure(ver != 0, || E::ZeroVersion)?;
        ensure(!stages.is_empty(), || E::EmptyStages)?;
        let (mut names, mut ids) = (BTreeSet::new(), BTreeSet::new());
        for (i, st) in stages.iter().enumerate() {
            let s = &st.name;
            ensure(!s.trim().is_empty(), || E::MissingStageName(i))?;
            ensure(names.insert(s), || E::DuplicateStageName(s.clone()))?;
            ensure(!st.steps.is_empty(), || E::EmptyStageSteps(s.clone()))?;
            for step in &st.steps {
                let k = &step.id;
                non_blank(k, "step ID")?;
                ensure(ids.insert(k), || E::DuplicateStepId(k.clone()))?;
                non_blank(&step.actor, "step actor")?;
                non_blank(&step.purpose, "step purpose")?;
            }
        }
        for st in &stages {
            let mut choices = BTreeSet::new();
            for tr in &st.transitions {
                non_blank(&tr.choice, "transition choice")?;
                let dup = || E::DuplicateTransitionChoice(st.name.clone(), tr.choice.clone());
                ensure(choices.insert(tr.choice.as_str()), dup)?;
                if let Some(t) = &tr.target {
                    let unk = || E::UnknownTransitionTarget(st.name.clone(), t.clone());
                    ensure(names.contains(t), unk)?;
                }
            }
        }
        Ok(Self {
            name: name.to_owned(),
            version: ver,
            stages,
        })
    }

    /// Returns the workflow name.
    #[must_use]
    pub fn name(&self) -> &str {
        &self.name
    }

    /// Returns the workflow revision number (`>= 1`).
    #[must_use]
    pub fn version(&self) -> u64 {
        self.version
    }

    /// Returns the workflow stages in their declared order.
    #[must_use]
    pub fn stages(&self) -> &[Stage] {
        &self.stages
    }

    /// Returns the stage with the exact declared `name`, if present.
    #[must_use]
    pub fn stage(&self, name: &str) -> Option<&Stage> {
        self.stages.iter().find(|st| st.name == name)
    }
}

/// Pure registry of immutable workflow revisions and permanently pinned items.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct WorkflowCatalog {
    revisions: BTreeMap<String, BTreeMap<u64, WorkflowDefinition>>,
    pins: BTreeMap<String, (String, u64)>,
}

impl WorkflowCatalog {
    /// Publishes an immutable workflow revision with a version strictly greater than prior ones.
    pub fn publish(&mut self, def: WorkflowDefinition) -> Result<(), WorkflowError> {
        use WorkflowError as E;
        if let Some(latest) = self.latest(&def.name).map(WorkflowDefinition::version) {
            let err = || E::NonMonotonicVersion(def.name.clone(), def.version, latest);
            ensure(def.version > latest, err)?;
        }
        let slot = self.revisions.entry(def.name.clone()).or_default();
        slot.insert(def.version, def);
        Ok(())
    }

    /// Returns the highest-versioned published revision for `workflow`, if any.
    #[must_use]
    pub fn latest(&self, workflow: &str) -> Option<&WorkflowDefinition> {
        self.revisions.get(workflow)?.values().next_back()
    }

    /// Returns a specific published revision of `workflow`, if present.
    #[must_use]
    pub fn get(&self, workflow: &str, version: u64) -> Option<&WorkflowDefinition> {
        self.revisions.get(workflow)?.get(&version)
    }

    /// Permanently pins a new item to the latest published revision of `workflow`.
    pub fn pin_item(&mut self, id: &str, wf: &str) -> Result<&WorkflowDefinition, WorkflowError> {
        use WorkflowError as E;
        non_blank(id, "item ID")?;
        ensure(!self.pins.contains_key(id), || {
            E::ItemAlreadyPinned(id.into())
        })?;
        let revs = self.revisions.get(wf).and_then(|r| r.values().next_back());
        let def = revs.ok_or_else(|| E::UnknownWorkflow(wf.to_owned()))?;
        let key = (def.name.clone(), def.version);
        self.pins.insert(id.to_owned(), key);
        Ok(def)
    }

    /// Returns the exact workflow revision permanently pinned for `item_id`, if present.
    #[must_use]
    pub fn definition_for_item(&self, item_id: &str) -> Option<&WorkflowDefinition> {
        let (workflow, version) = self.pins.get(item_id)?;
        self.get(workflow, *version)
    }
}

fn ensure(ok: bool, err: impl FnOnce() -> WorkflowError) -> Result<(), WorkflowError> {
    ok.then_some(()).ok_or_else(err)
}

fn non_blank(val: &str, field: &'static str) -> Result<(), WorkflowError> {
    ensure(!val.trim().is_empty(), || WorkflowError::BlankField(field))
}
