//! Runs the built `bouncer` binary the way a caller would.

#![allow(
    clippy::unwrap_used,
    reason = "a test that cannot start should stop with a panic"
)]

use assert_cmd::Command;

fn bouncer() -> Command {
    Command::cargo_bin("bouncer").unwrap()
}

#[test]
fn version_flag_prints_name_and_version() {
    let out = bouncer().arg("--version").assert().success();
    let stdout = String::from_utf8(out.get_output().stdout.clone()).unwrap();
    assert_eq!(
        stdout.trim(),
        format!("bouncer {}", env!("CARGO_PKG_VERSION"))
    );
}

#[test]
fn unknown_flag_is_a_usage_error() {
    bouncer().arg("--no-such-flag").assert().failure().code(2);
}
