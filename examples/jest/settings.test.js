// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// Walks Apple's Settings app with VoiceOver: only with TALKOVER_E2E=1, with Settings open on a booted simulator
// (TALKOVER_UDID, or the one booted simulator). VoiceOver speaks aloud.
// talkover is an ES module: Jest loads it with --experimental-vm-modules, which npm test passes.
import { walkAll } from 'talkover';

const walking = process.env.TALKOVER_E2E === '1' ? test : test.skip;

walking('VoiceOver starts at the heading of Settings, and has words for every stop', async () => {
  const stops = await walkAll({ bundleId: 'com.apple.Preferences', udid: process.env.TALKOVER_UDID, maxSteps: 5 });
  expect(stops[0].utterance).toMatch(/^Settings/);
  for (const stop of stops) expect(stop.utterance).toBeTruthy();
}, 120_000);
