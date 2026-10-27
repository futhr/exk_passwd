---
name: diagnose
description: "Diagnose observed generation, entropy, dictionary, buffered-selection or AtomVM failures. Minimize the failing boundary and retain deterministic causal evidence; skip feature planning without a failure."
user-invocable: false
---

# Diagnose a generation failure

Capture the failing public call, runtime/build mode, dictionary identity,
sanitized configuration shape and expected/actual error. Use synthetic fixtures;
never record real passwords, selected words or random buffers in diagnostics.

Separate the likely owners before changing code:

- Native or buffered range failure: compare `Random` and `Buffer` threshold,
  byte-width, rejection and refill behavior through their shared
  [Source](../../../lib/exk_passwd/random/source.ex).
- Wrong length or token: inspect `Config` validation, transformed dictionary
  filtering, `Token` and the order in
  [Password](../../../lib/exk_passwd/password.ex).
- Analysis mismatch: isolate collision/cardinality accounting in `Entropy`;
  compare seen assumptions with the blind heuristic rather than tuning ratings.
- AtomVM-only failure: inspect [browser prerequisites](../../../browser/README.md),
  protocol fixtures and compile-time portability branches. Native behavior and
  the downstream browser runtime are separate observations.

Reduce the input while retaining the rejection/refill, normalization, collision
or portability condition. Use one probe whose predicted outcome distinguishes
causes. The deterministic seam in
[SourceTest](../../../test/exk_passwd/random/source_test.exs) is test-build-only;
statistical [security smoke](../../../test/exk_passwd/security_test.exs) cannot
prove unbiased selection or cryptographic strength.

Fix the earliest faulty owner. When evidence rejects a hypothesis, remove only
the exploratory edits it motivated, preserving unrelated work and independently
useful diagnostics. Reopen the source/algorithm/consumer assumption when repeated
patches fail to explain the observation; do not accumulate fallback branches.
Retain the minimized regression and rerun the original failure plus affected
public pipeline tests.

Report the supported cause, changed owner and actual results. A missing runtime,
container or dependency is unavailable evidence. It does not authorize a
predictable source, hand-edited AVM bytes or a native-pass-as-browser claim.
