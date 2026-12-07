# Original scene/body metadata progress (#128)

This increment inventories documentation scene inputs. It does not complete
#128's common rendered surface or establish numeric parity. Current local
qualification and fresh metadata generation are complete; PR and CI outcomes are
not claimed here.

The three new tool-only files are `tool/parity/docs_scene_body_contract.dart`,
`tool/parity/src/model/docs_scene_body_contract.dart`, and
`tool/parity/test/docs_scene_body_contract_test.dart`. The CLI reuses normal
`readDocsScenes` without invoking selection factories or rendering. It retains
every supplied descriptor, scene/body, origin, order and all 17 fields, with raw
input hashes, exact clean source head/tree and a fresh disjoint output. Reviewed
mismatch declarations retain both platform source excerpts and byte ranges; an
empty book leaves every row unproved.

## Current integration and checks

Public main `ea4a6248ff220c4f2ef5fe18970b5ca8617e2dd0` was normally merged as
`0c833f6d7e6059d82b83c48d2eae82e253cae8db` (tree `960f231a3e1d9b2f0db74ea34f5ce22e6e096448`).
The three tool-source byte identities remained unchanged. Genuine offline
bootstrap exited 0 in 4.699 s. Fresh format/check/fatal analysis and the VM suite
then passed: 20 visible tests, no failures/skips, one excluded hidden loader,
no formatter delta, and official elapsed 45.025 s.

A separate current-source job passed all four stages in 82.629 s: unfiltered ALL
manifest export, declared full default/Button-default request books, and the
scene metadata export. Recorded source/input bookends retained 7,222 pins. The
fresh ALL contains 20,370 rows; its predeclared full default and Button-default
views contain 4,074 and 56 rows in original generated order with all 17 fields.

| Current default tag | Rows |
| --- | ---: |
| Playground | 328 |
| Preview | 1,238 |
| VariantRow | 260 |
| Anatomy | 280 |
| SizeSpec | 56 |
| Card | 1,912 |

The new default manifest is `ca1b48fb…` (9,140,285 bytes), ALL is `b7466698…`
(45,644,300 bytes), and metadata is `434b903f…` (38,510,479 bytes). Full hashes and
typed file references are in `original-scene-body-verification.json`. All 69,258 field rows remain
unproved, with no scalar values. Five reviewed Button demos produce 10 static
fixture-mismatch rows; the other 4,064 dispositions are unproved, never equivalent.
There are 195 source metadata references.

These are fresh current inputs, not old f750 data relabeled. The default manifest
has two added and two removed keys relative to retained original f750. One
`multiple-choice` whole Card changed, selecting `radio-group` with the same props:
its prose changed from arrow-key guidance to Jaspr Web form-name guidance. Its
reference changed from `docs-v2-4b6c6a7855efefac4fe49e83d9526396` to
`docs-v2-f04d6a2ebdcf64e5ea2f88d162a049d6` for both themes; the shared 4,072
descriptors are unchanged. This authored-input change earns no filtering,
equivalence, source-authentication or parity-trend credit.

A's final peer checked retained files, raw test IDs, literal output hashes,
recorded bookend maps, complete current descriptor/request/metadata relationships,
field statuses and the cohort delta. It did not rerun an SDK/parser/renderer or
create an independent full physical-source snapshot. Root's recorded 7,222-pin
bookends remain distinct from that file-only peer.

## Historical evidence remains separate

At historical b97, VM20 and the renamed export already passed; that output remains
`375677f7…` / 38,510,343 bytes with its original source epoch. Earlier records are
preserved: FIRST analysis failed on four style diagnostics with no VM execution;
proper fixes produced historical 7c72 VM19 and the first metadata export. The
initial full-metadata field name was corrected to `sceneMetadataSha256`, with a
relocation regression. Existing capture `sceneValueSha256` still hashes the
origin-excluding `DocsScene.identity`; the new full typed-metadata digest includes
origins and must not be joined to it as authentication.

The first independent file reader also failed on an invalid historical-origin
assumption. Explicit MANUAL2 retained all 54 additional origin changes in that
7c72 comparison (38 mockup-foldable, 16 table rows). Parser bytes matched and the
two Markdown hashes/lengths differed. Actual current origins remained intact;
full cross-epoch JSON equality and exact old edited-line attribution were not
claimed. Its completed 4,799-pin stage was transparently reused, not rehashed or
relabeled as a new snapshot.

The historical 7c72 existing-output control returned raw/official exit 2 with the
exact new-path guard, preserving all 15 prior positive files and directories in
bytes, modes, mtimes and membership. It was not rerun or relabeled at b97/current.
The b97 renamed export's first inline Python reader had a preserved version error;
its corrected readback did not retry the successful metadata producer.

## Scope and publication limits

No successful metadata or test result proves a shared case, mounted owner,
imperative writer, frame/context/constraint relation, crop or numeric comparison.
All those gates remain false. Product/docs UI, component APIs, design/tokens,
runtime dependencies and canonical comparison/baselines/thresholds are unchanged
by this increment. No canonical comparison was rerun.

The CI roster adds the existing VM test to the parity job's current
`dart test --concurrency=1` command. Permissions, timeouts and comparison criteria
are unchanged. This record covers local verification; PR and CI outcomes are
tracked separately in GitHub.
