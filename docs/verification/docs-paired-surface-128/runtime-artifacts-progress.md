# Retained runtime compiler artifacts (#128)

The optional runtime-artifact mode retains the actual first client compilation's
JavaScript and adjacent source map before the temporary compiler directory is
deleted. It adds diagnostic evidence to the normal capture path. **The actual
two-row capture failed; typed approval-reference closure also failed.** Bundle
and ledger integrity checks have separate results below.

## Capture path and scope

Use `tool/parity/capture_runtime_artifacts.dart` with
`--runtime-artifacts=NEW_EXTERNAL_DIR` and the ordinary manifest, output, work,
space and page flags. Surface/context companions keep their existing explicit
opt-ins. The new mode requires at least one real client-capture entry and passes
the whole requested roster to the shared driver; it does not filter rows or
compile an unused standalone substitute for server-only work.

Retention must be registered before the first loader call. Registration rejects
duplicate/late requests, freezes protected paths, and checks a fresh external,
disjoint destination without creating it. The existing process-wide
`Future<String>` still caches one compilation, including its failure. The same
`dart compile js -O1` operation produces the files and the string returned to the
normal harness. Retention copies those literal files before normal temporary
cleanup. It does not rewrite JS, the source-map directive or the returned string,
recompile per entry, publish through a cache getter, or substitute another map.
Missing/changed files and retention failures remain explicit failures.

The ordinary CLI, legacy config6/reply6/receipt8, v1 observation/pair gate and
canonical criteria remain unchanged. Component APIs, tokens, dependencies and
product rendering are unchanged. Diagnostic retention does not authenticate the
compiler, source ownership, a material DOM writer or browser execution.

## Qualified controls and source epochs

MANUAL2 passed format checks and analysis for six files and all 14 VM tests:
11 filesystem/link/currentness cases and three isolated real-Dart loader cases.
The latter compile a **synthetic minimal owned entrypoint**, testing concurrent
and post-success/post-failure Future identity, late/duplicate registration, and
frozen relative paths across caller-list/CWD changes. They do not execute the
resulting JS or capture the production application. FIRST remains a failed
invocation: four infos and one warning stopped analysis before tests.

Resource-setting correction: FIRST and MANUAL2 configured admission at
4,362,076,160 bytes (4.0625 GiB), despite earlier local updates saying 8 GiB.
Their runtime floor was 4 GiB; exact initial free bytes were not recorded.
Original configs and results remain unchanged. This corrects the resource claim,
not the recorded functional results. The later actual domain, production capture
and independent reader configured 8 GiB admission explicitly.

Quality ran on main `2b45f48cffd9c3f2b6253b7148dabd30ffd25aed` plus recorded working
files. The same six source bytes were later checkpointed in clean producer commit
`cfc914014d416066e98fc0b0ce0941969eb5874c`, tree
`755587c5bc68ec96ff7014ba14cfda321102fac3`. The quality invocation is not relabelled
as a clean-checkpoint run. Exact source and receipt digests are in
[runtime-artifacts-verification.json](runtime-artifacts-verification.json).

## Actual finite production capture

The current original manifest has 20,370 rows; its retained Button cohort has
280. This control declared the first **two original ordered Button rows** before
execution, retaining full descriptors and all 17 requested fields. It includes
the known liquidGlass failure and does not replace or qualify the full cohort.
The new two-row manifest and request book were both pinned before capture.

The producer exited **2** after 30.370 seconds: one completed defaultStyle row,
one failed liquidGlass row, and zero unattempted rows in this finite request.
The failure is
`button-docs-v2-a02c99c76cb05794257a49c7c156091b-light-liquidGlass`,
`DOCS_CAPTURE_SURFACE_DOM_DECLARATION_CHANGED`. The complete attribute guard
remains intact; no material effect, recipe, attribute or failure was excluded.

The original compiler manifest records adjacent `entry.js` (13,116,833 bytes)
and `entry.js.map` (4,872,357 bytes), raw SHA-256/modes, compiler argv/cwd,
consumed-text decoding and temporary-file bookends. Its
`consumedText.actualEmbeddedPayloadRelation` **remains null**. The independent
readback separately found one exact consumed-runtime-script payload in each of
the two original retained HTMLs; it did not modify that manifest. Both temporary
compiler inputs are gone, while their byte-exact retained copies survive.

Independent readback exited 0 after 12.644 seconds. It validated raw bundle
references, local directive/map-v3/file relationships, decoded consumed text,
both HTML payloads, and the original two-row/all-17 typed v1/context ledger:
one sampled and one notCompleted row, one available and one unavailable context,
14 observed and 20 unproved fields. Four copied bundle-metadata forgeries and
seven copied ledger-metadata/pointer forgeries rejected; these are data-integrity
controls, not actual authentication. Pristine input bookends remained exact.

Only the first completed canonical row passed the original canonical loader/DTO
and PNG CRC checks. Its PNG is byte-identical and its full **nonempty** `byRole`
object equals the earlier context-off ordinary control. Entire canonical JSON
files differ; no whole-file equality, parent-build execution, whole-matrix
invariance or numeric parity result is claimed. Producer and reader cleanup
completed without TERM, KILL or automatic retry.

## Failed typed approval-reference closure

The prepared browser goal 18 was absent; the actual capture used newly opened
21/p1. The actual config's `RootGORef` still contains the prepared approval's
SHA/size. **That typed-reference closure is failed.** The actual inline RootGO,
actual RootGO file and browser record separately match the original 122 executed
source pins. The browser record precedes the actual approval, which precedes the
original producer START. A later readback confirmed that literal chronology; it
is not a replacement or backdated preflight.

The prepared and actual files remain unchanged. Correct executable pins and
chronology do not repair the stale typed alias. This limitation stays separate
from raw bundle/payload/ledger integrity and from the real capture failure.

## Remaining proof

A source map is retained diagnostic data. Its mappings were not semantically
validated and its referenced source files were not opened automatically. Static
HTML payload equality does not authenticate execution of that payload. Source
authentication, pair eligibility, shared frame/checkpoint, crop correspondence,
whole paint extent and full parity remain unproved. This change adds evidence
without relaxing the strict owner guard or manufacturing a successful result.
