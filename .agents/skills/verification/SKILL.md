---
name: verification
description: "Select native library, security, benchmark or AtomVM consumer proof before handing off changed ExkPasswd behavior. Distinguish focused assertions, full gates, browser artifacts and actual Web Crypto execution; guidance-only edits use source checks."
user-invocable: false
---

# Verify the affected ExkPasswd boundary

Read [.check.exs](../../../.check.exs) and the runtime roles in
[CI](../../../.github/workflows/ci.yml). The library floor and the toolchain that
runs the complete quality gate differ. Use focused `mix test` paths for the
changed mechanism, then the application completion gate `mix check --no-retry`.
The 95% overall coverage floor belongs to the full run; a focused report is not
a replacement. Inspect failed and skipped components individually.

Select additional proof from the actual change:

| Mechanism | Evidence owner |
| --- | --- |
| Source/rejection/refill | `test/exk_passwd/random_test.exs`, `buffer_test.exs`, `random/source_test.exs`; deterministic adverse bytes, not only statistical samples |
| Dictionary/config/transform | Matching owner tests, manually altered structs, NFC/duplicates/length and effective collision cases |
| Entropy/rating | `test/exk_passwd/entropy_test.exs` and `strength_test.exs`; independently calculated small cases and documented assumptions |
| Package/API | `test/package_test.exs`, public API/doctests and affected consumer examples |
| AtomVM protocol | [browser guide](../../../browser/README.md): from `browser/`, `./scripts/test-core.sh`, then `./scripts/build-core.sh` when bundle proof is needed |

For [Livebooks](../../../notebooks/quickstart.livemd), check the package
requirement against the version in [mix.exs](../../../mix.exs). Evaluate
each affected notebook in order in its own fresh runtime, including setup
and any use of a custom transform. A version match alone misses protocols
consolidated before `defimpl`. The [contributor notebook](../../../notebooks/contributing.livemd)
loads a checkout, so verify it locally and report it separately from Hex.

Inspect scripts before running them. The browser commands use a pinned container
and produce an AVM bundle; they do not prove the downstream PWA/extension uses
Web Crypto correctly. That host owns import integrity, actual browser execution
and no-fallback tests. Benchmark scripts produce machine-specific outputs;
label smoke versus full measurement and preserve the run conditions.

For agent-guidance-only changes, parse YAML, check names/implicit selection,
local references and tracking/ignore/discovery boundaries. Do not install,
compile or invoke container/browser/benchmark lanes just to validate instructions.
Before an authorized heavy run, check available disk and intended output paths;
clean only disposable outputs created by that run, never shared caches or retained
artifacts. Unavailable prerequisites leave the corresponding claim unverified.

Bind results to behavior, source/dependency/config/dictionary identity, runtime,
fixture and command. Reuse unchanged relevant evidence with that scope; rerun
when its inputs change. Report actual passes, failures and not-run/unavailable
proof separately. A distribution smoke or a planned command is not security proof.
