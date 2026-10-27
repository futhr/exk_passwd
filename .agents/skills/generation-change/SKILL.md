---
name: generation-change
description: "Implement or review password generation, dictionary, transform, configuration or entropy changes. Trace single and buffered public behavior and preserve cryptographic selection and analysis; skip prose-only work."
user-invocable: false
---

# Generation and analysis changes

Start with the changed public call and the relevant
[security model](../../../docs/SECURITY.md). Identify whether the result changes
password material, accepted configuration, transformed dictionary membership or
an analysis claim. These need different assertions.

Trace [Password](../../../lib/exk_passwd/password.ex) through
`Config.validate!/1`, dictionary selection, custom transforms, tokens and
padding. Follow both `create/1` and `create_with_state/2` when the shared pipeline
changes; they share behavior, not necessarily byte-consumption order.
`Batch` must not bypass validation of manually modified structs.

For selection, inspect [Random](../../../lib/exk_passwd/random.ex),
[Buffer](../../../lib/exk_passwd/buffer.ex) and their common
[Source](../../../lib/exk_passwd/random/source.ex). Derive the byte width,
acceptance threshold and refill behavior independently of the implementation.
Use the existing test-only source seam to hit rejection, max=1, large bounds and
refill edges as applicable. Never enable that seam in production or replace a
failed cryptographic source with predictable material.

For dictionaries/transforms, check NFC normalization, duplicates, transformed
length filtering and effective collisions before selection. Follow the existing
`Dictionary` and `Entropy` owners rather than compensating in UI labels. Seen
entropy and the blind heuristic have different assumptions; test the changed
cardinality or deduction with a small independently calculable dictionary.
Do not infer entropy from a sample that happens to contain unique passwords.

Retain a public acceptance case and the relevant refusal or boundary case for
each changed invariant. Confirm that a regression fails at its intended
assertion before fixing a defect; dependency/startup failure is not that proof.
Useful owners include [random tests](../../../test/exk_passwd/random_test.exs),
[buffer tests](../../../test/exk_passwd/buffer_test.exs),
[adversarial cases](../../../test/exk_passwd/adversarial_test.exs) and
[entropy tests](../../../test/exk_passwd/entropy_test.exs).
Review assertions against the plausible broken implementation, not coverage alone.

Keep native Unicode semantics separate from the explicit AtomVM ASCII boundary.
If that consumer is affected, read [its guide](../../../browser/README.md) and
select its protocol evidence separately. Return the owning change, observed
before/after behavior and the validation selected under
[verification](../verification/SKILL.md).
