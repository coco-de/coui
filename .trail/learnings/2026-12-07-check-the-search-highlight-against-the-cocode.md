---
title: Check the search highlight against the actual dialog background
author: Cocode
date: 2026-12-07
branch: goccd/cmd-k-search-selected
cost: { minutes: 7, tokens: 9290 }
id: l-8d32632a
scope: repo
status: active
src: agent
touches:
  - docs_site/lib/components/docs_search.dart
  - packages/coui_web/lib/src/components/control/command/command.dart
---

## Decided

Give the docs search palette a stronger selection fill through its style slot. In the live dark theme the default selected row and the dialog both computed to RGB 42, 43, 44, even though the keyboard cursor and ARIA selection were updating. Keep the first result visible when the controlled query changes by resetting the list scroll alongside the cursor.

## Tried and ruled out

The Command markup tests passed. The row class and aria-selected confirmed the keyboard cursor was updating. Chromium's computed colors showed the highlight and panel were visually identical in dark mode.

## Watch out

Opening the palette, jumping to the bottom, and then typing `table` exposed a second invisible-selection case. The old scroll offset survived refiltering, so Enter could activate the first result above the viewport. Verify the selection's visible bounds and Enter destination as well as its computed fill.

In the code:

- `docs_site/lib/components/docs_search.dart` uses `CoreCommandStyle.itemHighlightColor` with `CoreColors.surfaceContainerHighest`.
- `packages/coui_web/lib/src/components/control/command/command.dart` resets the cursor on a query prop change and returns the list to the top after render.
