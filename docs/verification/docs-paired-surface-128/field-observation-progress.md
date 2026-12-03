# Actual selected-field observations (#128)

The legacy docs-frame reports remain unchanged. This step adds synchronous field reads from the actual Button, production paint and exact Text owners proved by #129, plus a separate strict observation model. It does not wire the new quantity into the production coordinator or grant comparison eligibility.

## Observed and unproved channels

| Normal unit fixture | Actual values | Explicitly unproved |
| --- | --- | --- |
| Native, light and dark | 13 | border color, outline width/offset, opacity |
| Web, normal document assets | 14 | outline width/offset, opacity |

Every record retains all 17 fields. A missing Native border declaration does not invent a color. Exterior InjectedCast, unsupported paint/text representations and transforms retain explicit unproved results. Web rectangles under ancestor transforms are withheld as layout-box observations. Parent-constraint correspondence and whole-paint crop bounds are still unproved.

The padding witness follows the mounted Container/AnimatedContainer, DecoratedBox, Padding and RenderPadding declarations and values. It separates current own padding from border stroke insets and reads interpolated animation values. Text reads use the actual RenderParagraph or original DOM Text leaf, with retained declaration/render identities. Equal-valued replacements and changes to current raw channels invalidate cached observations.

The additive model retains every requested key and field. Observed values, absence claims with proof references and unproved reasons have distinct states. Structural readiness does not imply numeric equality or authenticated eligibility. Required border/outline dependencies cannot be omitted; cycles reject; local frame IDs may differ. With no connected producer authenticator, authenticated eligibility stays false. Canonical snapshots, loader, comparator and CLI outcomes are unchanged.

## Executed checks

- 56 **synthetic** pure-model/gate tests; scoped formatting and fatal-info analysis passed.
- 8 normal-factory Native padding tests passed.
- 9 Native sampling tests passed, including raw geometry changes, foreign padding/span inputs, alpha precision and equal-valued RichText replacement. The final test-only cascade formatting change received separate analysis/equivalence review; its runtime snapshot remains distinct.
- Actual Ego: three fresh documents passed on final compiled JS: normal sampling, external ancestor transform, external letter-spacing change. Both negatives preserve owner declarations, reject the cached sample, inspect a fresh sample and restore the external input exactly.

`field-observation-verification.json` records source/evidence hashes and the executed scope. Native unit receipt authority hashes are mechanics-only fixtures, not whole-capture attestation. No real producer authenticator, cross-platform comparison or whole-corpus parity pass is claimed.

Earlier failures are retained: the first standalone Web page omitted normal head assets; an intermediate negative-control cleanup left an empty style attribute after using the live CSSOM. Normal asset wiring and attribute-based test input fixed those fixture problems. Observer values, expected field counts and comparison criteria were preserved.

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

Serve the generated `index.html` on loopback. Use its exported normal readiness scripts, then call `__COUI_DOCS_BUTTON_SAMPLE__('ready')`, followed by one negative command on each fresh document: `ancestor-transform` or `external-letter-spacing`. The shared fixture also awaits actual font readiness and two animation frames before sampling; it supplies no expected font or field values.

For ordinary browser tests, install the generated `docs_button_sample_test.html` beside `tool/parity/test/web/docs_button_sample_test.dart` before running that test. It uses the pinned package:test custom-HTML bootstrap and the same normal head. Remove the generated HTML afterward; its embedded assets should not be committed. The ordinary adapter was analyzed but was not executed here; the compiled actual Ego entry exercises the same three shared controls.

The only dependency metadata change declares the already-resolved universal_web 1.1.1+1 as a direct root development dependency for its public typed DOM API. Genuine offline resolution changed its lock classification only. No component implementation, design token, package export or public component API changed.

## Archive trace fixture

The first PR CI run reported 2,506 passed, one failed and one skipped in the parity suite. The failing pre-existing archive test compared complete CDP traces from two runs whose cleanup poll counts depended on wall-clock scheduling. Both archive trace scenarios now request the same immediate exact environment restoration from the fake Page. Complete method-list equality and the HTML/sampler assertions remain; delayed/fallback restoration tests and production transport/timeouts are unchanged. Scoped analysis and all 54 backend protocol tests passed after this fixture correction. The original CI failure remains preserved.
