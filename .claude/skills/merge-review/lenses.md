# The four lenses

Each lens is one reader with one concern. A lens reports only what falls under it.

## Correctness

Does the code do what it must, on every path?

- What happens on the error path, the empty input, the largest input, the input that is
  nearly right?
- Can it panic? Slicing, indexing, arithmetic that overflows, a `RefCell` borrowed twice.
- Is a failure ever turned into a success, a default or an empty value without saying so?
  In a gate that is the worst bug there is: unknown must never come out as a pass.
- Does it behave the same on every run? Look for the order of a hash map, the clock, the
  locale, the current directory, and anything read from the environment.
- Does the change do what its tests and its names say it does?

## Security and what comes in from outside

What can go wrong when the input is hostile, and what does the change let in?

- Paths, file contents and command output come from the work being judged. Treat them as
  written by someone who wants a pass. Look for a path that leaves its folder, text that
  reaches a shell, and input whose size nobody limits.
- Does anything leave the machine? Every send needs a destination a person allowed.
- New dependencies: is each one needed, kept up, and small enough to read? What does it pull
  in after it?
- Does the change weaken a check? A lint switched off, a test deleted or loosened, a step
  taken out of `scripts/ci.sh`, a rule relaxed in `deny.toml`, or an unrequested workflow edit.
  Each of these is a blocking finding unless the change is explicitly a governance PR about that
  check or workflow update (never mixed with product code).

## Tests

Would these tests fail if the code were wrong?

- For each behavior the change adds: which test fails when it is broken? Name it.
- Look for tests that cannot fail: no assertion, an assertion on a value the test itself
  built, an expected value copied from what the code printed, a mock of the thing under test.
- Read the mutants result in the evidence. A missed mutant is a line no test defends.
- Are the edges tested, or only the middle?
- Do the tests depend on order, timing, the network or each other?

## Design and upkeep

Would you want to own this?

- Does the change belong in this codebase, and in this crate? `bouncer-core` stays pure: no
  files, no network, no clock.
- Is it as small as it can be? Look for code nothing calls, an abstraction with one user, an
  option nobody asked for, and work beyond what the task named.
- Will the next reader understand it without the author? Names, the shape of the types, and
  comments that say why.
- Does it repeat something the codebase already has?
- Does it break something that other code or other people rely on: a file format, a command's
  output, an exit code?
