---
title: Keep existing Forest links distinct from the daisyUI forest preset
author: Cocode
date: 2026-12-07
branch: feat/docs-navbar-presets
id: l-4edcdf0a
scope: repo
status: active
src: agent
touches:
  - docs_site/README.md
  - docs_site/i18n/ui/en.i18n.json
  - docs_site/i18n/ui/ko.i18n.json
  - docs_site/lib/components/site_palette.dart
  - docs_site/lib/components/site_theme_dom_stub.dart
  - docs_site/lib/components/site_theme_dom_web.dart
  - docs_site/lib/components/surface_style_switcher.dart
  - docs_site/lib/i18n/translations_en.g.dart
  - docs_site/lib/i18n/translations_ko.g.dart
  - docs_site/lib/layouts/site_chrome.dart
---

## Decided
Keep legacy palette names for CoUI brand families. Prefix fixed preset identifiers in shared palettes and browser preferences so the two Forest choices survive navigation and reload independently.

## Tried and ruled out
Using the preset name directly as the storage and query value reassigned an existing forest brand preference to the daisyUI forest preset. The latter has a fixed brightness and changes more than the brand accent.

## Watch out
In the code: docs_site/web/docs-appearance.js resolves legacy palette=forest together with the existing brightness preference. The daisyUI Forest share uses palette=preset%3Aforest. Check both URLs when changing preset restoration.
