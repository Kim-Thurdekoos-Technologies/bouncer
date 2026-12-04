//! The `bouncer` command.
//!
//! It has no subcommands yet. It exists so that the build, the tests and the release path are
//! exercised from the first commit.

use clap::Parser;

/// Holds work an AI made against a locked list of rules, and lets it out on a verdict.
#[derive(Debug, Parser)]
#[command(name = "bouncer", version = bouncer_core::version(), about)]
struct Cli {}

fn main() {
    let Cli {} = Cli::parse();
}
