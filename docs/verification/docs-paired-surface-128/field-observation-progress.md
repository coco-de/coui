# Actual selected-field observations (#128)

The legacy docs-frame reports remain unchanged. This step adds synchronous field reads from the actual Button, production paint and exact Text owners proved by #129, plus a separate strict observation model. It does not wire the new quantity into the production coordinator or grant comparison eligibility.

## Observed and unproved channels

| Normal unit fixture | Actual values | Explicitly unproved |
| --- | --- | --- |
| Native normal default fixture, light and dark | 14 | border color, outline width/offset |
| Web, normal document assets | 15 | outline width/offset |

Every record retains all 17 fields. A missing Native border declaration does not invent a color. Exterior InjectedCast, unsupported paint/text representations and transforms retain explicit unproved results. Web rectangles under ancestor transforms are withheld as layout-box observations. Parent-constraint correspondence and whole-paint crop bounds are still unproved.

The padding witness follows the mounted Container/AnimatedContainer, DecoratedBox, Padding and RenderPadding declarations and values. It separates current own padding from border stroke insets and reads interpolated animation values. Text reads use the actual RenderParagraph or original DOM Text leaf, with retained declaration/render identities. Equal-valued replacements and changes to current raw channels invalidate cached observations.

The additive model retains every requested key and field. Observed values, absence claims with proof references and unproved reasons have distinct states. Structural readiness does not imply numeric equality or authenticated eligibility. Required border/outline dependencies cannot be omitted; cycles reject; local frame IDs may differ. With no connected producer authenticator, authenticated eligibility stays false. Canonical snapshots, loader, comparator and CLI outcomes are unchanged.

## Historical executed checks (before the owned-opacity update)

- 56 **synthetic** pure-model/gate tests; scoped formatting and fatal-info analysis passed.
- 8 normal-factory Native padding tests passed.
- 9 Native sampling tests passed, including raw geometry changes, foreign padding/span inputs, alpha precision and equal-valued RichText replacement. The final test-only cascade formatting change received separate analysis/equivalence review; its runtime snapshot remains distinct.
- Actual Ego: three fresh documents passed on final compiled JS: normal sampling, external ancestor transform, external letter-spacing change. Both negatives preserve owner declarations, reject the cached sample, inspect a fresh sample and restore the external input exactly.

`field-observation-verification.json` records source/evidence hashes and the executed scope. Native unit receipt authority hashes are mechanics-only fixtures, not whole-capture attestation. No real producer authenticator, cross-platform comparison or whole-corpus parity pass is claimed.

Earlier failures are retained: the first standalone Web page omitted normal head assets; an intermediate negative-control cleanup left an empty style attribute after using the live CSSOM. Normal asset wiring and attribute-based test input fixed those fixture problems. Observer values, expected field counts and comparison criteria were preserved.

## Owned Button opacity update

The consumed samplers now distinguish the Button's own nominal opacity from paint alpha. Native follows the retained, closed component-to-production-paint path, rechecks its owners, settled layer/animation state and dirty bits, and reads the nominal coefficient. Quantized layer alpha is a consistency check, not the sampled coefficient. Unsupported, missing or dirty paths remain unproved; an empty or unknown path cannot default to 1. Stage ancestors and caller-owned child/leading/trailing slots are excluded. Web reads the retained root's actual computed `opacity`, requires a finite value in 0..1 and retains the exact raw string; it does not multiply stage or child opacity.

The Native normal default fixture therefore retains **14 observed + 3 unproved** fields: border color and the two exterior-focus fields remain unproved. The actual Web fixture retains **15 observed + 2 unproved**, retaining the two focus fields. All 17 fields and the original scalar policy remain present. These local observations establish neither source authentication nor cross-engine eligibility.

- At actual `f39fdead`, independent readback verified **186 Native tests across eight complete suites**, zero failures/skips, scoped format/fatal analysis of nine files, all 32,474 START/EOF input pins and owned-resource closure.
- At actual `3143ccca`, the stronger run verified **97 tests** (15 sample-witness +82 VariantRow tests) and all 70 original VariantRow cases: **7 variants ×2 themes ×5 styles**. All 14 default-style rows observed literal opacity 1. Across the 70 opacity dispositions, 50 are observed and 20 stay unproved: liquidGlass and neoBrutalism each retain 4 observed/10 unproved; defaultStyle, claymorphism and neumorphism each retain 14 observed. Unsupported effect paths are not converted into neutral opacity.
- At actual `67a15352`, the fourth compiler attempt independently verified **two entries /six JS-map-dependency artifacts** and their complete dependency/source-map closure. This is compile-only evidence, not browser execution. The three-line fixture correction retains the actual nested original Text when the Button has a leading icon.

**Current Web execution and independent readback passed at `67a15352`.** The third actual execution closed exit0 after six fresh normal documents and 11 shared fixture callbacks: six `ready` calls plus the five existing negative/control commands. Root recorded own opacity 0.375, stage/slot opacity 0.25 excluded from the own value, stale-cache rejection, exact cached raw reads, 20 finished HTTP responses, loader completion, exact native restoration and closed owned resources. No metrics override was set. Independent readback verified the complete inputs, callbacks, HTTP, events and cleanup. The same generated normal HTML/JS was opened in six fresh loaders and default realms; this is one authored harness. A normal browser may canonicalize invalid CSS; these controls do not pretend an invalid assignment supplied malformed parser input. Earlier launcher/partial failures remain failed historical evidence.

The reused full 20,370-entry manifest remains an actual `2bae67e3` input. The normal harness checks one original descriptor against the current parser/probes; this does not regenerate or qualify the whole manifest at `67a15352`. The earlier 9-test Native and three-document Web results above retain their historical scope. No canonical JSON/PNG loader, comparator, CLI, public library API, design token, threshold or proof flag changes. All eight eligibility/proof flags remain false; #128 and #8 stay open.

## Context fixture paint completion

The first PR #292 CI execution at `1eedf81c` failed two existing context tests. Both read the previous sample immediately after a direct render-object layout/direction change, before completing paint. The whole local context suite reproduced those two failures at that unchanged head.

The fixture update at `b36c3ead` keeps the dirty-path rejection, then runs the original pipeline's layout, compositing-bit and paint phases. It asserts that the original owners, sizes, requested finite/unbounded constraints, changed used direction and original RichText declaration survive. The original context-specific rejection assertions remain. It adds no widget rebuild, source rebind, factory retry, ignored test or guard relaxation.

Scoped format/fatal analysis and all **24 tests** (context 9 + sample witness 15) passed at `b36c3ead`. The earlier 186/97-test and Web qualification records keep their actual execution epochs; the original nine qualified Dart blobs are unchanged. The failed CI and RED results remain historical failures. This fixture timing fix changes no opacity rule, normalizer, library API, design token or eligibility flag.

## Normal browser document

A bare compiled JS page lacks CoUI utility CSS and theme variables. Generate the document through `fixtures/generate_docs_button_sample_harness.dart`, which calls the unchanged `writeHarnessFile` with the original ThemeConfig, vendored Tailwind, local fonts/icons and docs-shell loaders. It copies the compiled entry byte-for-byte and cross-checks one real Button Playground descriptor, including all 17 fields, against the current parser/probes. Its source manifest epoch remains explicit; selecting a unit descriptor does not re-export or relabel the whole manifest.

Use the repository-pinned Dart SDK from the workspace root:

```sh
dart compile js -O2 --packages=.dart_tool/package_config.json \
  -o <owned-dir>/docs-button-sample.js \
  tool/parity/test/web/fixtures/docs_button_sample_ego.dart
dart tool/parity/test/web/fixtures/generate_docs_button_sample_harness.dart \
  --manifest=<genuine-manifest.json> --manifest-sha256=<actual-manifest-sha256> \
  --manifest-source-head=<manifest-commit> \
  --compiled-js=<owned-dir>/docs-button-sample.js --compiled-sha256=<actual-sha256> \
  --source-head=<asset-baseline-commit> --source-tree=<asset-baseline-tree> \
  --out=<fresh-owned-output>
```

Serve the generated `index.html` on loopback. Use its exported normal readiness scripts, then call `__COUI_DOCS_BUTTON_SAMPLE__('ready')`, followed by one command on each fresh control document: `ancestor-transform`, `external-letter-spacing`, `own-opacity`, `external-stage-opacity` or `slot-child-opacity`. The current six-document/11-callback actual Ego execution passed at `67a15352`, with independent readback complete; the earlier three-document run remains historical evidence. The shared fixture also awaits actual font readiness and two animation frames before sampling; it supplies no expected font or field values.

For ordinary browser tests, install the generated `docs_button_sample_test.html` beside `tool/parity/test/web/docs_button_sample_test.dart` before running that test. It uses the pinned package:test custom-HTML bootstrap and the same normal head. Remove the generated HTML afterward; its embedded assets should not be committed. The ordinary adapter was analyzed but was not executed here; the historical compiled actual Ego entry exercised the same three shared controls. The expanded controls passed in the current actual Ego execution; their independent readback is complete. This does not claim an ordinary package:test browser-reporter execution.

The only dependency metadata change declares the already-resolved universal_web 1.1.1+1 as a direct root development dependency for its public typed DOM API. Genuine offline resolution changed its lock classification only. No component implementation, design token, package export or public component API changed.

## Historical archive trace fixture

The first PR CI run reported 2,506 passed, one failed and one skipped in the parity suite. The failing pre-existing archive test compared complete CDP traces from two runs whose cleanup poll counts depended on wall-clock scheduling. Both archive trace scenarios now request the same immediate exact environment restoration from the fake Page. Complete method-list equality and the HTML/sampler assertions remain; delayed/fallback restoration tests and production transport/timeouts are unchanged. Scoped analysis and all 54 backend protocol tests passed after this fixture correction. The original CI failure remains preserved.
