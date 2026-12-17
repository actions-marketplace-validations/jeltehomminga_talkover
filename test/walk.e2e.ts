// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// A real walk: only with TALKOVER_E2E=1 and TALKOVER_UDID, a booted simulator with Settings open. VoiceOver speaks aloud.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { test } from 'node:test';
import { walk } from '../dist/index.js';

const udid = process.env.TALKOVER_UDID;

test('Settings, stopped by abort after 3 stops: the first says Settings, and VoiceOver is off afterwards',
  { skip: process.env.TALKOVER_E2E !== '1' || !udid }, async () => {
    const controller = new AbortController();
    const stops: { utterance: string | null }[] = [];
    await assert.rejects(async () => {
      for await (const stop of walk({ bundleId: 'com.apple.Preferences', udid, signal: controller.signal })) {
        stops.push(stop);
        console.log(stop.index, stop.utterance);
        if (stops.length === 3) controller.abort();
      }
    }, { name: 'AbortError' });
    assert.match(stops[0].utterance ?? '', /Settings/);
    const voiceover = execFileSync('xcrun', ['simctl', 'spawn', udid!, 'defaults', 'read', 'com.apple.Accessibility',
      'VoiceOverTouchEnabled'], { encoding: 'utf8' });
    assert.equal(voiceover.trim(), '0');
  });
