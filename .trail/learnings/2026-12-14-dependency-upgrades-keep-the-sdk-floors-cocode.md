---
title: "Dependency upgrades keep the SDK floors, and a breaking package change gets its own commit"
author: Cocode
date: 2026-12-14
branch: build/flutter-3.50.3
id: l-6b5fc7f0
scope: repo
status: active
src: agent
touches:
  - ".github/workflows/publish.yaml"
  - packages/coui_web/pubspec.yaml
  - release-please-config.json
---

## Decided
- Published packages keep their Dart and Flutter SDK floors when dependencies move to the latest. Raising a floor raises the language version, which turns on new lints in thousands of places and gives consumers nothing.
- coui_web requires the Jaspr 0.24 beta although the older range also resolved with it: the maintainer asked for the beta. Until Jaspr 0.24 is stable, coui_web publishes through its own jobs.
- A breaking change to one package goes in its own commit, and that pull request is rebase-merged. Release versions are computed per commit for every package the commit touches, so one squashed breaking commit would bump every touched package a minor.

## Tried and ruled out
- Raising the Flutter package's SDK floor to 3.13 during the upgrade: about 2,500 new primary-constructor lints.
- Changing the documented Web install command: tests keep it identical across the docs, the agent skills and the MCP guide, and editing those copies would pull more packages into the breaking release.

## Watch out
pub warns when a stable package depends on a prerelease and its dry run exits 65, so the shared setup-dart publish workflow cannot publish coui_web. The web jobs accept that one warning only.

In the code: `.github/workflows/publish.yaml` (validate-web, package-web, publish-web), `release-please-config.json`, `packages/coui_web/pubspec.yaml`.
