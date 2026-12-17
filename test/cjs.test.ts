// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { join } from 'node:path';
import { after, beforeEach, test } from 'node:test';
import { pathToFileURL } from 'node:url';
import { cleanup, env, kept, pkg, repo, reset } from './fakes.ts';

after(cleanup);
beforeEach(reset);
Object.assign(process.env, env);
const require = createRequire(import.meta.url);
const { walk, walkAll } = require(join(pkg, 'dist', 'cjs', 'index.js')) as typeof import('../src/index.ts');

test('the package name: import gives the ES module build, require the CommonJS one, and package.json', () => {
  assert.equal(import.meta.resolve('talkover'), pathToFileURL(join(repo, 'dist', 'index.js')).href);
  assert.equal(require.resolve('talkover'), join(repo, 'dist', 'cjs', 'index.js'));
  assert.equal(require.resolve('talkover/package.json'), join(repo, 'package.json'));
  assert.equal(typeof walk, 'function');
  assert.equal(typeof walkAll, 'function');
});

test('walkAll through the CommonJS build finds bin/talkover', async () => {
  const stops = await walkAll({ bundleId: 'x', udid: 'U' });
  assert.equal(kept('args'), 'walk --udid U --bundle-id x');
  assert.equal(stops.length, 2);
});

test('the types of the require side: a .cts file that requires talkover', () => {
  // node16, as nodenext lets a .cts file require ES module types and so would not notice them here.
  const tsc = spawnSync(join(repo, 'node_modules', '.bin', 'tsc'), ['--ignoreConfig', '--noEmit', '--strict',
    '--module', 'node16', '--types', 'node', '--skipLibCheck', 'test/require.cts'], { cwd: repo, encoding: 'utf8' });
  assert.equal(tsc.stdout, '');
  assert.equal(tsc.status, 0);
});
