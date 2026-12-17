// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// A copy of the built package in a temp folder, with fake-talkover as its bin/talkover, a run.sh that holds only
// its oldest= line, and the fakes of xcodebuild and xcrun first on PATH.
import { copyFileSync, cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

export const repo = fileURLToPath(new URL('..', import.meta.url));
export const work = mkdtempSync(join(tmpdir(), 'talkover-test-'));
export const pkg = join(work, 'pkg');
export const home = join(work, 'home');
const fake = join(work, 'fake');

mkdirSync(join(pkg, 'bin'), { recursive: true });
mkdirSync(join(pkg, 'ios'));
cpSync(join(repo, 'dist'), join(pkg, 'dist'), { recursive: true });
copyFileSync(join(repo, 'package.json'), join(pkg, 'package.json'));
copyFileSync(join(repo, 'test', 'fake-talkover'), join(pkg, 'bin', 'talkover'));

export const setOldest = (version: string) => writeFileSync(join(pkg, 'ios', 'run.sh'), `oldest=${version}\n`);

export const env = { PATH: `${join(repo, 'test', 'bin')}:${process.env.PATH}`, HOME: home, FAKE: fake };

/** A clean state for fake-talkover, and run.sh's oldest back at 27.2. */
export function reset() {
  rmSync(fake, { recursive: true, force: true });
  mkdirSync(fake);
  setOldest('27.2');
}

/** What fake-talkover kept, such as its args; undefined when it did not run. */
export const kept = (name: string) =>
  existsSync(join(fake, name)) ? readFileSync(join(fake, name), 'utf8').replace(/\n$/, '') : undefined;

export const cleanup = () => rmSync(work, { recursive: true, force: true });
