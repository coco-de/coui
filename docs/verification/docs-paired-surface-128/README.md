# Documentation capture surface mismatch (#128)

This is the failing starting point for #128, captured at `d118578c`. Both full captures and their independent integrity readers completed. Integrity verifies faithful recording; it does not prove that the two fixtures represent the same surface.

The first original Button Playground demonstrates the mismatch:

| Native preview | Web documentation stage |
| --- | --- |
| ![Native preview](button-playground.before.flutter.png) | ![Web documentation stage](button-playground.before.web.png) |

The Native snapshot is800×200 and contains the Button preview. The Web snapshot is558×374 and includes the platform ToggleGroup. Their legacy first-text measurements therefore also come from different widgets. The actual component must not be modified to make those measurements match.

All six documentation tags have frame or owner differences. Some named demos also have different authored bodies; `button/states` contains four Native buttons versus ten Web buttons plus captions. A selector-only change cannot make those fixtures equivalent.

`baseline.json` records the executed full-domain diagnostic counts and original-file hashes. The unchanged BOTH/BOTH report retains every failure. A separate original pixel-only run covers all4,074 pairs without replacing the property result. No product-defect total or pass claim is inferred from these reports.

The fix must declare corresponding actual surfaces and real paint/text owners before capture, preserve scene inputs and all keys/fields/criteria, and retain an explicit mismatch for differently authored fixtures until a shared case definition is proved. Hiding controls, selecting by measured values, copying expected styles into probes, or dropping cases is not a valid fix.

## First implemented owner recipe

The new `docs-selected-component-surface-v1` witness authenticates the real Button returned by the normal Playground factory. It follows retained declaration and mount identities to the Button, its production paint owner and its exact declared Text leaf. It supplies no expected layout, paint or typography values. The normal documentation controls stay mounted.

Native follows the original preview receipt and declared frame children, separates the exterior FocusOutline from Button fill, and prunes caller-owned slots before authenticating production paint. Web follows the existing current-route proof, the original Playground action seat and Button/Text declarations, then validates their actual DOM nodes, complete declared attribute roster and sole physical text leaf. Same-valued replacement objects and DOM nodes are not interchangeable with those retained owners.

This is a bounded foundation for #128. The witness is not wired into the production capture coordinator, and it does not establish all 17 measurement channels, corresponding cross-platform constraints or whole-paint crop bounds. Opaque named demos and unsupported scenes remain explicitly unproved. The existing 4,074-key reports, thresholds, failures and legacy quantities remain unchanged.

Scoped verification and the actual Ego control outcomes are recorded in `owner-witness-verification.json`. Native runtime results refer to their retained pre-format snapshot; the final source has separately reviewed equivalent logic and passing scoped static checks.

## Web frame-context collector

The [Web companion progress](web-frame-context-companion-progress.md) and [verification record](web-frame-context-companion-verification.json) document the opt-in live collector and its controls. The actual full Button run retained all 280 rows and reported two liquidGlass declaration failures. It does not establish paired surfaces, source authentication or whole parity.
