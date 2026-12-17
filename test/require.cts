// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// Only type-checked, by cjs.test.ts: the types that require('talkover') gives.
import talkover = require('talkover');

const stops: Promise<talkover.Utterance[]> = talkover.walkAll({ bundleId: 'com.example.app' });
