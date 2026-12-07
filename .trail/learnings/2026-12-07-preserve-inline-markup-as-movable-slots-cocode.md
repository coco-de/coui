---
title: Preserve inline markup as movable slots when translating the rendered CoUI docs
author: Cocode
date: 2026-12-07
branch: feat/docs-header-language-repository
id: l-0f17dddc
scope: repo
status: active
src: agent
touches:
  - ".github/workflows/deploy.yaml"
  - docs_core/lib/components/web_preview.dart
  - docs_core/lib/internal/preview/web_playground_view.dart
  - docs_core/lib/shared/docs_locale.dart
  - docs_core/lib/shared/docs_search_index.dart
  - docs_site/README.md
  - docs_site/lib/components/docs_search.dart
  - docs_site/lib/components/live_preview_panel.dart
  - docs_site/lib/components/preview_gallery.dart
  - docs_site/lib/components/site_header.dart
---

## Decided
Localize complete rendered sentences and carry their inline elements as numbered slots. Korean particles and English word order can place the same API name or linked guide at opposite ends of a sentence. Keep the element and its target when moving it, then translate the visible link text separately.

## Tried and ruled out
Extracting individual text nodes loses the surrounding sentence. Sending raw inline markup to translation also produced plausible English with missing or altered code and links. For those entries, give the translator short opaque slot IDs and their context separately, then restore the originals.

## Watch out
In the code: docs_site/tool/i18n/messages.dart matches numbered slots against the source, while docs_site/test/components/locale_messages_test.dart exercises a sentence that moves both a link and an API name. Keep these checks when refreshing the Slang document catalogs.
