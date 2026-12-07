//! Pure hash-bound rule lock and out-of-band tamper verification.

use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

/// Errors returned when constructing or confirming a rule lock with invalid inputs.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RuleLockError {
    /// An artifact identifier was empty or contained only whitespace.
    BlankArtifactId,
    /// A content hash was empty or contained only whitespace.
    BlankContentHash,
    /// The confirming actor was empty or contained only whitespace.
    BlankActor,
    /// The caller-supplied timestamp was empty or contained only whitespace.
    BlankTimestamp,
    /// No protected artifacts were supplied for the lock.
    EmptyArtifactSet,
    /// A restored lock version was zero.
    ZeroVersion,
    /// Incrementing the active lock version would overflow `u64`.
    VersionOverflow,
}

impl fmt::Display for RuleLockError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::BlankArtifactId => "artifact ID must not be blank",
            Self::BlankContentHash => "content hash must not be blank",
            Self::BlankActor => "actor must not be blank",
            Self::BlankTimestamp => "timestamp must not be blank",
            Self::EmptyArtifactSet => "at least one protected artifact must be supplied",
            Self::ZeroVersion => "restored lock version must be at least 1",
            Self::VersionOverflow => "active lock version overflow",
        })
    }
}

impl std::error::Error for RuleLockError {}

/// A non-blank identifier for one protected rule artifact.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ArtifactId(String);

impl ArtifactId {
    /// Creates an artifact identifier, rejecting empty or whitespace-only text.
    pub fn new(raw: impl Into<String>) -> Result<Self, RuleLockError> {
        non_blank(raw, RuleLockError::BlankArtifactId).map(Self)
    }

    /// Returns the identifier as a string slice.
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl fmt::Display for ArtifactId {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// A non-blank exact content hash bound to a protected artifact.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ContentHash(String);

impl ContentHash {
    /// Creates a content hash, rejecting empty or whitespace-only text.
    pub fn new(raw: impl Into<String>) -> Result<Self, RuleLockError> {
        non_blank(raw, RuleLockError::BlankContentHash).map(Self)
    }

    /// Returns the hash as a string slice.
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

/// Expected and observed hashes for a locked artifact whose content changed out of band.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HashMismatch {
    /// The exact content hash recorded when the rule set was locked.
    pub expected: ContentHash,
    /// The differing content hash presented during verification.
    pub actual: ContentHash,
}

/// The deterministic gate verdict for a rule-lock check before a downstream transition.
#[must_use = "a gate verdict must be checked"]
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RuleLockVerdict {
    /// Rules are locked and every locked artifact matches its recorded content hash.
    Clear {
        /// The active lock version verified by this check.
        version: u64,
    },
    /// No rule lock has been confirmed yet.
    BlockedNotLocked,
    /// At least one locked artifact was missing or had an altered content hash.
    BlockedTampered {
        /// The active lock version whose artifacts did not match.
        version: u64,
        /// Locked artifact IDs absent from the presented artifact set.
        missing: BTreeSet<ArtifactId>,
        /// Locked artifact IDs whose presented content hash differed from the locked hash.
        altered: BTreeMap<ArtifactId, HashMismatch>,
    },
}

/// An immutable, confirmed rule-lock snapshot bound to exact artifact content hashes.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RuleLock {
    version: u64,
    actor: String,
    confirmed_at: String,
    artifacts: BTreeMap<ArtifactId, ContentHash>,
}

impl RuleLock {
    /// Confirms a nonempty set of protected artifacts, incrementing the active lock version.
    pub fn confirm(
        previous: Option<&Self>,
        actor: impl Into<String>,
        confirmed_at: impl Into<String>,
        artifacts: BTreeMap<ArtifactId, ContentHash>,
    ) -> Result<Self, RuleLockError> {
        let base = previous.map_or(0, Self::version);
        let version = base.checked_add(1).ok_or(RuleLockError::VersionOverflow)?;
        Self::restore(version, actor, confirmed_at, artifacts)
    }

    /// Restores a previously confirmed rule lock from persisted metadata (`version >= 1`).
    pub fn restore(
        version: u64,
        actor: impl Into<String>,
        confirmed_at: impl Into<String>,
        artifacts: BTreeMap<ArtifactId, ContentHash>,
    ) -> Result<Self, RuleLockError> {
        if version == 0 {
            return Err(RuleLockError::ZeroVersion);
        }
        let actor = non_blank(actor, RuleLockError::BlankActor)?;
        let confirmed_at = non_blank(confirmed_at, RuleLockError::BlankTimestamp)?;
        if artifacts.is_empty() {
            return Err(RuleLockError::EmptyArtifactSet);
        }
        Ok(Self {
            version,
            actor,
            confirmed_at,
            artifacts,
        })
    }

    /// Returns the monotonically increasing lock version (`>= 1`).
    #[must_use]
    pub fn version(&self) -> u64 {
        self.version
    }

    /// Returns the actor who confirmed this rule lock.
    #[must_use]
    pub fn actor(&self) -> &str {
        &self.actor
    }

    /// Returns the caller-supplied timestamp recorded for this rule lock.
    #[must_use]
    pub fn confirmed_at(&self) -> &str {
        &self.confirmed_at
    }

    /// Returns the locked artifact IDs mapped to their exact content hashes.
    #[must_use]
    pub fn artifacts(&self) -> &BTreeMap<ArtifactId, ContentHash> {
        &self.artifacts
    }

    /// Checks whether presented artifact hashes match the active lock for a downstream transition.
    pub fn check_transition(
        active: Option<&Self>,
        observed: &BTreeMap<ArtifactId, ContentHash>,
    ) -> RuleLockVerdict {
        if is_unlocked(active) {
            return RuleLockVerdict::BlockedNotLocked;
        }
        let version = active.map_or(0, Self::version);
        let (mut missing, mut altered) = (BTreeSet::new(), BTreeMap::new());
        for (id, expected) in active.into_iter().flat_map(|lock| &lock.artifacts) {
            if let Some(actual) = observed.get(id) {
                if actual != expected {
                    let (expected, actual) = (expected.clone(), actual.clone());
                    altered.insert(id.clone(), HashMismatch { expected, actual });
                }
            } else {
                missing.insert(id.clone());
            }
        }
        if missing.is_empty() && altered.is_empty() {
            return RuleLockVerdict::Clear { version };
        }
        RuleLockVerdict::BlockedTampered {
            version,
            missing,
            altered,
        }
    }
}

fn is_unlocked(active: Option<&RuleLock>) -> bool {
    active.is_none()
}

fn non_blank(raw: impl Into<String>, err: RuleLockError) -> Result<String, RuleLockError> {
    let value = raw.into();
    (!value.trim().is_empty()).then_some(value).ok_or(err)
}
