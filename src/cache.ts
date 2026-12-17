// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// Where npm's talkover builds the runner: one folder per Xcode build and TalkOver version, so that each builds once.
import { existsSync, rmSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { version } from './environment.js';

export const cacheRoot = () => join(homedir(), 'Library', 'Caches', 'talkover');

/** The folder for run.sh's TALKOVER_BUILD_DIR. */
export const buildDir = (xcodeBuild: string) => join(cacheRoot(), xcodeBuild, version);

/** Removes every build. Returns the folder it removed, or undefined when there was none. */
export function clearCache(): string | undefined {
  const folder = cacheRoot();
  if (!existsSync(folder)) return undefined;
  rmSync(folder, { recursive: true, force: true });
  return folder;
}
