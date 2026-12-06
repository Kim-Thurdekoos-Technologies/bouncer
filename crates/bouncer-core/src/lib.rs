//! Bouncer's core: the types and the rules of judgement.
//!
//! This crate is pure. It reads no files, opens no sockets and asks no clock, so everything in
//! it can be tested with plain values. Anything that touches the outside world belongs in
//! another crate.
//!
//! Nothing of the engine is built yet. The description of what it will hold is
//! `docs/verification-engine-2026-12-03.md`.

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

    #[test]
    fn version_is_non_empty() {
        assert!(!version().is_empty());
    }
}
