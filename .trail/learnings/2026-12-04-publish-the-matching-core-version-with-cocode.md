---
title: Publish the matching Core version with Flutter and Web
author: Cocode
date: 2026-12-04
branch: release-please--branches--main
id: l-14abfd8b
scope: repo
status: active
src: agent
touches:
  - packages/coui_core/pubspec.yaml
  - packages/coui_flutter/pubspec.yaml
  - packages/coui_web/pubspec.yaml
---

## Decided

When a release changes Core, align the Flutter and Web dependency constraints with the Core version in that release before merging the release PR. Publish Core first and confirm pub.dev resolves the target version before pushing either platform's publishing tag.

## Tried and ruled out

The generated release PR bumped all three package versions without updating the platform constraints. A workspace can resolve its own packages locally, while a consumer of a published platform package resolves Core from pub.dev. For a pre-1.0 caret constraint, the old minor explicitly excludes the new minor.

## Watch out

Check the resolved Core version in a fresh consumer with no overrides as well as the workspace checks. A successful package upload alone does not verify the hosted dependency combination.

In the code:

- In release PR #122, `packages/coui_core/pubspec.yaml` moves to `0.196.0`. Change `coui_core: ^0.195.0` to `coui_core: ^0.196.0` in `packages/coui_flutter/pubspec.yaml` and `packages/coui_web/pubspec.yaml`.
- `docs/contributing/publishing.md` and `.github/workflows/publish.yaml` describe the `pub-coui_*-v*` tags used by the registry.
