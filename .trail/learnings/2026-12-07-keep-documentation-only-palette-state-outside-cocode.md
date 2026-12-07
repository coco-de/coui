---
title: Keep documentation-only palette state outside the HTML attributes reconciled by Jaspr
author: Cocode
date: 2026-12-07
branch: feat/docs-color-palettes
id: l-b36f0b2c
scope: repo
status: active
src: agent
touches:
  - ".github/workflows/deploy.yaml"
  - docs_core/lib/components/web_preview.dart
  - docs_site/README.md
  - docs_site/i18n/ui/en.i18n.json
  - docs_site/i18n/ui/ko.i18n.json
  - docs_site/lib/components/docs_search.dart
  - docs_site/lib/components/preview_gallery.dart
  - docs_site/lib/components/site_theme_controls.dart
  - docs_site/lib/components/site_theme_toggle.dart
  - docs_site/lib/components/site_theme_tools.dart
---

## Decided
Keep the palette choice on the persistent script element in the document head because Jaspr rebuilds the root attribute set from its own declarations. Scope the palette CSS to that element and let the existing theme control own brightness.

## Tried and ruled out
Setting the palette directly on the document root passed repeated swatch changes. The first brightness toggle then removed it when the island rendered. A swatch-only test cannot detect this interaction.

## Watch out
In the code: docs_site/web/docs-appearance.js owns the selection; docs_site/lib/components/site_palette.dart generates the matching CSS. Verify the palette still applies after toggling brightness, opening search and switching language in the same document.
