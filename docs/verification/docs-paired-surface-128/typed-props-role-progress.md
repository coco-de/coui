# Typed Playground role extensions (#128)

The additive observation channel now has explicit recipes for Badge,
ValidationBadge, single Chip, OutlinedContainer, Label, Text and TextBlock, in
addition to the existing Button recipe. Selection uses the original singleton
props declaration and the actual selected component, independently of the page
slug. Every original row and all 17 fields remain present.

The normal Chip Playground currently requests a pair. It remains unsupported;
single-Chip tests supply explicit normal-factory props without changing the
Markdown default. Demo, example, compound and other scene tags keep their
unproved results. Recipe availability is not complete field coverage.

Native and Web keep separate typed paths to their actual normal returns. Named
roles distinguish primary text from Label's required marker, Chip prefixes and
close controls, and Badge's dot form. Text uses its actual text owner below the
normal wrapper, rather than reporting the wrapper's width. TextBlock's mounted
Builder return is retained. OutlinedContainer's outer paint and inner padding
remain distinct. Current declarations, render objects/DOM leaves and raw values
are guarded; no replacement factory is called to infer values.

Missing required text owners are source errors. Known absent/unsupported text,
paint, border or effect representations retain explicit unproved fields.
Text-only recipes supply no invented box paint. Actual SurfaceBlur backgrounds
are composite and remain unproved; exterior shadow, outline, opacity, constraint
and whole-paint limitations remain. New Web scalar border observations require
exact uniform four-side widths/colors and applicable styles before the existing
normalization. The original Button parser path is preserved.

No component implementation, public component API, token or dependency file is
changed. Canonical captures and comparison contracts remain unchanged. No real
producer authenticator or shared-case/constraint/crop correspondence is supplied;
source-authenticated eligibility remains false.

## Qualified local scope

- Native: 47 tests passed, comprising 27 new controls and 20 original Button
  regressions. One five-file fatal-info analysis and scoped formatting passed.
- Web/shared: 79 VM tests passed, including 64 existing Playground protocol
  cases. Thirteen files have clean analysis through the explicitly recorded
  complete/changed-file runs; source hashes distinguish their epochs. The
  production runtime and a normal-factory Ego control entry compiled.
- The final shared declaration differs from the Native runtime snapshot only
  by an adjacent literal split preserving the same Chip reason string. Actual
  runtime and source checkpoints retain their original identities.

Earlier diagnostics and failures are preserved: two Native writer fixtures
omitted required dependencies, a narrowed import omitted Column, and a Web
border test exposed premature width rounding before uniformity validation.
Their corrections preserve production guards, canonical dependencies and the
original Button parsing behavior.

Actual Ego controls and current-manifest producer captures are pending at this
checkpoint. Authored browser adapters were analyzed rather than executed by the
implementation agents. No whole-corpus parity result is claimed.
