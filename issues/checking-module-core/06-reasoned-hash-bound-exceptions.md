# Support reasoned exceptions and hash-bound finding acceptance

## Outcome

An authorized owner can retry after repair, send work back, go on where allowed, or accept one finding, with go-on and accepted findings bound to exact content hashes.

## Done when

- Accepting one finding records actor, reason, and content hash, keeps other open findings blocking, and clears the block once the final open finding is accepted.
  `checking_core::accepts_findings_until_block_clears`
- Changing the underlying content hash expires both accepted findings and hash-bound go-on exceptions so the check blocks again.
  `checking_core::expires_exceptions_on_content_change`
- Authorized send-back, eligible hash-bound go-on recording actor and reason, and post-repair retry without a reason all advance work cleanly.
  `checking_core::applies_send_back_go_on_and_retry`
- Unauthorized actors, blank reasons on reasoned exceptions, disallowed targets, or unblocked states are refused without mutating state.
  `checking_core::refuses_invalid_exception_and_retry`

## Not in this slice

- First-failure routing and consecutive-repeat detection.
- CLI commands or SQLite storage for exceptions.

## Read first

- issues/checking-module-core/epic.md
- docs/adr/0004-module-boundaries-and-storage.md
- docs/description/feature-catalog.md
- docs/description/glossary.md
- AGENTS.md
