//! Pure verdict check for required measurements.
//!
//! A workflow supplies a nonempty set of required measurement identifiers and the available
//! measurement results keyed by identifier. The check clears only when every required measurement
//! has a passing result, and holds otherwise while keeping missing or unavailable measurements
//! distinct from measured failures.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

/// Errors returned when constructing invalid inputs for a required-measurement check.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MeasurementInputError {
    /// A measurement identifier was empty or contained only whitespace.
    BlankMeasurementId,
    /// No required measurement identifiers were provided.
    EmptyRequiredSet,
}

impl fmt::Display for MeasurementInputError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BlankMeasurementId => f.write_str("measurement ID must not be blank"),
            Self::EmptyRequiredSet => {
                f.write_str("at least one required measurement ID must be supplied")
            }
        }
    }
}

impl std::error::Error for MeasurementInputError {}

/// A non-blank identifier for one required or reported measurement.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct MeasurementId(String);

impl MeasurementId {
    /// Creates a measurement identifier, rejecting empty or whitespace-only text.
    pub fn new(raw: impl Into<String>) -> Result<Self, MeasurementInputError> {
        let value = raw.into();
        if value.trim().is_empty() {
            return Err(MeasurementInputError::BlankMeasurementId);
        }
        Ok(Self(value))
    }

    /// Returns the identifier as a string slice.
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for MeasurementId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// The reported outcome for a single measurement identifier.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MeasurementResult {
    /// The measurement produced a usable value that met its limit.
    Passed,
    /// The measurement produced a usable value that failed its limit.
    Failed,
    /// The measurement produced no usable result.
    Unavailable,
}

/// The deterministic gate verdict for a set of required measurements.
#[must_use = "a gate verdict must be checked"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum MeasurementVerdict {
    /// Every required measurement has a passing result.
    Clear,
    /// At least one required measurement failed its limit or had no usable result.
    Hold {
        /// Required measurement IDs with no usable result (absent or unavailable).
        missing: BTreeSet<MeasurementId>,
        /// Required measurement IDs whose measured result failed its limit.
        failed: BTreeSet<MeasurementId>,
    },
}

/// A nonempty, deterministically ordered set of required measurement identifiers.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RequiredMeasurements(BTreeSet<MeasurementId>);

impl RequiredMeasurements {
    /// Builds a required set from an iterator of identifiers, rejecting an empty set.
    pub fn new(
        ids: impl IntoIterator<Item = MeasurementId>,
    ) -> Result<Self, MeasurementInputError> {
        let set: BTreeSet<MeasurementId> = ids.into_iter().collect();
        if set.is_empty() {
            return Err(MeasurementInputError::EmptyRequiredSet);
        }
        Ok(Self(set))
    }

    /// Returns the required measurement identifiers in deterministic order.
    #[must_use]
    pub fn ids(&self) -> &BTreeSet<MeasurementId> {
        &self.0
    }

    /// Judges supplied measurement results against this nonempty set of required identifiers.
    ///
    /// Every required ID must map to [`MeasurementResult::Passed`] for the verdict to be
    /// [`MeasurementVerdict::Clear`]. Absent or [`MeasurementResult::Unavailable`] required IDs
    /// are reported in `missing`; [`MeasurementResult::Failed`] required IDs are reported in
    /// `failed`. Results for IDs not in this required set are ignored.
    ///
    /// ```
    /// use std::collections::{BTreeMap, BTreeSet};
    /// use bouncer_core::required_measurements::{
    ///     MeasurementId, MeasurementInputError, MeasurementResult, MeasurementVerdict,
    ///     RequiredMeasurements,
    /// };
    ///
    /// let metric_a = MeasurementId::new("metric_a")?;
    /// let metric_b = MeasurementId::new("metric_b")?;
    /// let required = RequiredMeasurements::new([metric_a.clone(), metric_b.clone()])?;
    /// let results = BTreeMap::from([(metric_a, MeasurementResult::Passed)]);
    ///
    /// assert_eq!(
    ///     required.judge(&results),
    ///     MeasurementVerdict::Hold {
    ///         missing: BTreeSet::from([metric_b]),
    ///         failed: BTreeSet::new(),
    ///     }
    /// );
    /// # Ok::<(), MeasurementInputError>(())
    /// ```
    pub fn judge(
        &self,
        results: &BTreeMap<MeasurementId, MeasurementResult>,
    ) -> MeasurementVerdict {
        let mut missing = BTreeSet::new();
        let mut failed = BTreeSet::new();

        for id in &self.0 {
            let outcome = results.get(id).copied();
            if has_no_usable_result(outcome) {
                missing.insert(id.clone());
            } else if is_failed(outcome) {
                failed.insert(id.clone());
            }
        }

        if missing.is_empty() && failed.is_empty() {
            MeasurementVerdict::Clear
        } else {
            MeasurementVerdict::Hold { missing, failed }
        }
    }
}

fn has_no_usable_result(result: Option<MeasurementResult>) -> bool {
    match result {
        None | Some(MeasurementResult::Unavailable) => true,
        Some(MeasurementResult::Passed | MeasurementResult::Failed) => false,
    }
}

fn is_failed(result: Option<MeasurementResult>) -> bool {
    match result {
        Some(MeasurementResult::Failed) => true,
        None | Some(MeasurementResult::Passed | MeasurementResult::Unavailable) => false,
    }
}
