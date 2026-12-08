//! Bouncer's core: the types and the rules of judgement.
//!
//! This crate is pure. It reads no files, opens no sockets and asks no clock, so everything in
//! it can be tested with plain values. Anything that touches the outside world belongs in
//! another crate.

pub mod exceptions;
pub mod failure_routing;
pub mod human_confirmations;
pub mod human_gates;
pub mod idempotent_writes;
pub mod required_measurements;
pub mod rule_changes;
pub mod rule_locks;
pub mod workflow_definitions;

/// The version of the engine, as written in the workspace manifest.
#[must_use]
pub fn version() -> &'static str {
    env!("CARGO_PKG_VERSION")
}

#[cfg(test)]
mod tests {
    use super::version;

    #[test]
    fn version_is_the_manifest_version() {
        assert_eq!(version(), env!("CARGO_PKG_VERSION"));
        assert_eq!(version().split('.').count(), 3);
    }
}
