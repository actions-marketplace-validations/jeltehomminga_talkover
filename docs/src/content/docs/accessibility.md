---
title: Accessibility of this site
description: How this site was tested for accessibility, with what and when, and how to report a problem.
---

This site should work for everyone who reads it, with or without a screen reader. Here is what was tested, and what was not yet.

## What was tested

- **What:** every page of the built site, the page "not found" included: 13 pages.
- **With:** axe-core 4.14.1, through `@axe-core/playwright` 4.14.1, in Google Chrome 159, with the rules for WCAG 2.2 at levels A and AA. In this repo: `npm run check:a11y` in `docs/`.
- **How:** the light theme, in a window of 1280 by 720 pixels.
- **When:** 15 December 2026.
- **Result:** no violations on any page.
- **Left for a person:** axe could not decide the contrast of two things, so we measured their colours ourselves, in the light and the dark theme. The ⌘ key on the search button: 10.1 to 1 and 8.6 to 1. The links under "On this page": 7.0 to 1 and 5.3 to 1. WCAG asks for 4.5 to 1.

An automated check finds only part of the problems. A page without violations can still be hard to use.

## What was not tested yet

- With the keyboard alone.
- With a screen reader: VoiceOver on the Mac and on the iPhone, or another one.
- The dark theme.
- Zoom to 200 percent.
- Reduced motion.

A check of these by hand is planned.

## Choices we made

- Audio never plays by itself. A recording, when a page has one, has its controls and the same words as text next to it.
- Every picture has a text alternative.
- Code wraps to the next line instead of scrolling sideways.
- The search button shows its keyboard shortcut, Ctrl K, or ⌘ K on a Mac, and its name says the shortcut too. So what you see on the button and what a screen reader says match.

## Report a problem

<!-- The address assumes the repo name "talkover", as in astro.config.mjs. -->

If something on this site is hard to use for you, please open an issue on [GitHub](https://github.com/jeltehomminga/talkover/issues). Say which page, what you used (for instance a browser and a screen reader), and what went wrong.
