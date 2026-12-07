---
title: Read CoUI theme defaults from their CSS consumers as well as root variables
author: Cocode
date: 2026-12-07
branch: feat/docs-theme-editor
id: l-c1405e57
scope: repo
status: active
src: agent
touches:
  - ".github/workflows/deploy.yaml"
  - docs_site/README.md
  - docs_site/i18n/docs_en.i18n.json
  - docs_site/i18n/docs_ko.i18n.json
  - docs_site/lib/components/site_header.dart
  - docs_site/lib/components/surface_style_switcher.dart
  - docs_site/lib/main.server.dart
  - docs_site/web/docs-shell.css
---

## Decided
When exporting a theme from the documentation site, use each token’s actual unit and the fallback used by the kit. A preview can look correct even when the exported value is invalid because the browser silently ignores the declaration.

## Tried and ruled out
Reading every numeric default from computed root properties produced NaN for shadow strength in the native preset. The preview still had a shadow: the consuming shadow expression supplies a default of one when the root does not define it.

## Watch out
In the code: docs_site/web/theme-generator/editor.js reads dimension defaults and distinguishes the unitless shadow strength. Check the exported CSS for non-finite values in a fresh native preset, before any preset with explicit geometry has been selected.
