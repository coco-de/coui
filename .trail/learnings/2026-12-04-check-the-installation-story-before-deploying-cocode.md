---
title: Check the installation story before deploying new release docs
author: Cocode
date: 2026-12-04
branch: docs/published-release-pinning
id: l-9e980954
scope: repo
status: active
src: agent
touches:
  - docs_core/content/changelog.md
  - docs_core/content/getting-started.md
  - docs_site/lib/components/release_timeline.dart
---

## Decided

When a release changes how consumers install CoUI, check both the quick start and the version-pinning section before publishing the site, because each page provides separate installation instructions.

## Tried and ruled out

A direct rebuild would have rendered the new release numbers alongside the old claim that Core was unavailable on pub.dev, because the version widgets are generated from the workspace while the package-pinning example is handwritten.

The first docs PR check rejected all CoUI registry links because its rule predated hosted releases. The check now reads each matched package manifest to keep flagging unpublished workspace packages.

## Watch out

Verify both the release numbers and the installation example on the public Pages build. A hosted platform package already declares a compatible Core dependency, so the historical Git override can direct a consumer to a different source.

In the code:

- Read `docs_core/content/getting-started.md` and `docs_core/content/changelog.md` together. The changelog's `CurrentVersion` and `ReleaseTimeline` widgets do not update the prose around them.
- Release PR #122 published Flutter `0.200.0` and Web and Core `0.196.0`; both platform packages require Core `^0.196.0`.
- The docs guard is in `docs_core/test/registry/docs_api_sync_test.dart`.
