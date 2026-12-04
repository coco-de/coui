# Actual capture sidecars (#128)

The opt-in sidecar connects the selected Button Playground owner and field
samplers to the existing Flutter matrix runner and Ego capture runner. Canonical
PNG/property files, the canonical loader/comparator, and default capture options
retain their existing contracts. The old Web runtime configuration and reply
still have six keys, and its receipt still has eight, including when the new
channel is enabled. A separate versioned head declaration supplies its request.

Every original request row and all 17 fields remain present. Unsupported scenes
and unattempted rows retain explicit unproved fields. A successful synchronous
read has a separate raw event, request digest, retained-owner evidence and field
references. Later file-write failures preserve that real event alongside the
failure. Capture failures remain failures; the Ego runner still stops at its
first failure.

The event digest identifies recorded data. It does not authenticate that data.
The version 1 digest uses a tagged JSON tree and exact Float64 number bits, so
JavaScript spelling changes such as `1.0` to `1` do not invalidate references.
It normalizes signed zero, uses no epsilon or measurement rounding, and rejects
integral magnitudes outside JavaScript's exact safe range. This typed digest is
distinct from the ordinary byte SHA-256 used to identify artifact files.
Local frame/source-proof references and shared-case references remain null.
Declared context explicitly names unpaired platform settling and host policies;
it does not prove corresponding constraints, phase or crop bounds. Producer
authentication, comparison eligibility and canonical cutover remain unavailable.

## Generate the request

From a clean source checkout, record its actual head/tree and the original
manifest's digest. Use the repository-pinned Dart SDK. The generator preserves
the manifest order and exact full descriptors, parses each scene from its actual
document, and declares all 17 field dependencies before either engine reads.
The output must be a new path outside the checkout.

```sh
dart tool/parity/docs_surface_request.dart \
  --manifest=<original-manifest.json> --manifest-sha256=<actual-sha256> \
  --source-head=<actual-clean-head> --source-tree=<actual-clean-tree> \
  --capture-id=<predeclared-run-label> --out=<external-request-book.json>
```

Scene support derives from `DocsCaptureSurface.supportsButtonPlayground`; the
generator has no key whitelist and supplies no expected appearance values.
Its Git and manifest checks identify its input snapshot, not a trusted runtime
proof or a claim that every requested scene is implemented.

## Enable the independent output

For the Ego runner, add both options to the ordinary capture command:

```sh
--docs-surface-observations=<fresh-external-directory> \
--docs-surface-request-book=<external-request-book.json>
```

These options are independent of `--box-observations`. The current normal
document assets, runtime compilation, readiness, screenshot and cleanup paths
are reused. Supported values are read from the retained actual Button/paint/Text
owners during the first synchronous exchange, with current-sample guards.

For the Flutter runner, set both environment variables and run the normal
manifest matrix test from `packages/coui_flutter`:

```sh
PARITY_MANIFEST=<original-manifest.json> \
PARITY_OUT=<canonical-output-directory> \
PARITY_DOCS_SURFACE_OBSERVATIONS_OUT=<fresh-external-directory> \
PARITY_DOCS_SURFACE_REQUEST_BOOK=<external-request-book.json> \
flutter test --no-pub --tags=parity test/parity/flutter_capture_matrix_test.dart
```

Its official mounted receipt is enabled independently of the old box-observation
flag. Sampling uses the final mounted return after integer-width capture, before
another pump or await. A missing required owner/source receipt is an error.

## Verification scope

Focused verification covers 13 request/event-model cases, six filesystem guard
cases, four artifact-writer cases and 64 existing Playground protocol cases.
These are 87 distinct VM tests, rather than the sum of repeated runs. The model
includes an actual Node JSON round trip; synthetic identities exercise protocol
mechanics and grant no source authentication.

Eleven Native tests passed, including final mounted receipt binding, unchanged
PNG bytes, unsupported rows, missing required source and read preservation after
write failures. A test Overlay initially retained its first builder closure;
the corrected fixture follows the production runner's existing width-keyed
Overlay lifecycle and verifies the final actual return. Production receipt
guards were preserved. A final writer-only cascade change received separate
clean analysis; its preceding runtime snapshot remains distinct.

The first genuine coordinator run at source `8937f4df` passed all 56 Native
captures; an independent reader verified all 56 sidecars, 56 JSONs and 56 PNG
CRCs. Its two supported reads each contain 13 observed and four unproved fields;
54 unsupported rows remain fully unproved.

Web FIRST failed before client mounting. Its one failed and 55 unattempted rows
retain every field as unproved. A diagnostic reload of the same failed input
identified the nested Maps returned by Dart's JS `dartify()` boundary. The new
decoder had incorrectly required String-typed Map generics. It now checks actual
String keys recursively, preserves the closed schemas and rejects non-JSON
values. A compiled Dart JS control successfully decodes that genuine retained
56-row book through `dartify()`. CI runs the same control on a freshly generated
Button request book; this is metadata verification, not a capture verdict.

Corrected source `79453857` then completed all 56 normal captures on each
platform. Independent readers verified all ordered records and fields, canonical
JSONs and PNG CRCs. Native has 26 observed and 926 unproved fields; Web has 28
observed and 924 unproved fields. Each platform has two actual reads and 54
unsupported rows. Both Web Playground HTMLs contain the same freshly compiled
production runtime (byte SHA-256 `8f770655f50702c0ea08dd11f03cc1eb9d8b1335d2735106a8aaf91b67272970`).
That digest identifies embedded byte ranges, not a separately retained compiler
output file.

The full source export still contains 20,370 combinations, and the default-style
request book retains 4,074 rows. Executed captures here cover the predeclared
56-row Button/defaultStyle subset. Prior failures and captures retain their
original source identities. The browser contract adapter was analyzed and has
not been executed; genuine Ego coordinator captures are recorded separately.
No complete cross-platform parity result is claimed.
