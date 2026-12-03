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
