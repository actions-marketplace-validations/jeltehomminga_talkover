// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// CommonJS, so that both builds can load it: the ES module build has no __dirname, the CommonJS one no import.meta.
import { basename, join } from 'node:path';

/** The folder of the package, with bin/, ios/ and package.json: one up from dist/, two up from dist/cjs/. */
export const root = join(__dirname, basename(__dirname) === 'cjs' ? '../..' : '..');
