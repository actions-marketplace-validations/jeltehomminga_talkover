# Plan: TalkOver as an npm package

Goal: React Native and Expo developers run `npx talkover walk` without a clone, and tests call `walk()` from JavaScript. The npm package wraps the shell entry points; `ios/run.sh` stays the one engine, and Homebrew, `install.sh`, a clone and the GitHub Action keep working as they do.

Decided with the maintainer on 2026-12-17:

- **One version for everything.** The first npm release is TalkOver 0.8.0, from the same tag `v0.8.0` as the GitHub Release and the Homebrew formula. `package.json` holds the same version as `static let version` in `Run.swift`; `release.yml` checks both against the tag.
- **One release workflow.** The npm publish is a second job in `release.yml`, after the GitHub Release.
- **The new flags in both entry points.** `run.sh` learns `--max-steps`, `--out` and a walk without `--udid`, so the `talkover` of npm and the `talkover` of Homebrew take the same words. Exit 2 means "this Mac or simulator is not ready", in both.
- **The example walks Apple's Settings.** TalkOver has no test app of its own; the e2e test and the Jest example walk `com.apple.Preferences`, as `examples/settings/` does.

## What `run.sh` gets

Small changes, each with its checks in `ios/test-run.sh`:

1. `TALKOVER_BUILD_DIR`: when set, the runner is built there instead of in `ios/build` or the user's cache folder; `doctor` looks there too, and a relative path is relative to the caller. Nothing else changes in how it builds: still `xcodebuild build-for-testing` for `generic/platform=iOS Simulator`, no signing, only when the sources are newer than the last build.
2. `walk --max-steps N`: the same as `--max-moves N` (the walk stops after N moves of VoiceOver). Both are accepted; giving both is an error.
3. `--out <file>` for `walk`, `audit` and `tree`: the JSON lines go into that file, made or overwritten, instead of stdout. Relative to the caller's folder, as `--pictures` is.
4. `--udid` may be left out of `walk`, `audit`, `tree` and `turn`: with exactly one booted simulator with iOS 27.2 or later, that one is used and stderr says which; with none or several, exit 2 with the list. `doctor` already finds them; the walk shares that code.
5. Exit codes: 0 ran to its end; 1 could not run, failed or was stopped (also a usage error and a held lock); **2 not ready**: no macOS, Xcode or iOS runtime older than 27.2, the simulator not booted, too old or not found, or `doctor` with a failed check; 128+n for a signal before the runner starts (130 for Ctrl-C). Today these cases exit 1. `talkover diff` keeps its own 0, 1, 2.

## The package

```
package.json          name talkover, version = Run.swift's, Apache-2.0, "type": "module",
                      "os": ["darwin"], "engines": {"node": ">=20"}, "bin": {"talkover": "dist/cli.js"},
                      "exports": import gives dist/index.js, require gives dist/cjs/index.js, each with its
                      types, and ./package.json; "main" and "types" for the CommonJS build, for tools
                      that ignore "exports"; "files" as below, no postinstall
tsconfig.json         plain tsc, module nodenext, declarations on; no bundler
tsconfig.cjs.json     the CommonJS build of src/index.ts and what it imports, in dist/cjs, with a
                      package.json there that says "type": "commonjs"; the command stays an ES module
src/cli.ts            the npx command
src/index.ts          walk(), walkAll(), the types
src/engine.ts         starts run.sh, reads its lines, stops it
src/environment.ts    the guard: macOS, Xcode, iOS runtime
src/root.cts          the package folder, from __dirname: CommonJS, so that both builds can load it
src/cache.ts          the build folder and cache clear
test/*.test.ts        node:test, no test framework to install; Node's type stripping runs them (22.18 or later)
examples/jest/        its own package.json; not in the package
```

Runtime dependencies: none. Dev dependencies: `typescript` and `@types/node`. Tests run with Node's own `node --test`, on a copy of the built files with a fake `bin/talkover`.

`files`: `dist`, `bin/talkover`, `lib/diff.zsh`, `ios/run.sh`, `ios/TalkOverRunner`, `ios/TalkOver.xcodeproj/project.pbxproj`, `ios/TalkOver.xcodeproj/xcshareddata`, `schema`, `LICENSE`, `NOTICE`, `README.md`. Never `ios/build`, `xcuserdata`, `docs`, `examples` or `.github`. A test runs `npm pack --dry-run --json` and compares the list of files with the list it expects.

### The build cache

The Node side sets `TALKOVER_BUILD_DIR` to `~/Library/Caches/talkover/<Xcode build version>/<package version>/`, the build version from the second line of `xcodebuild -version` (such as `27C5040e`). A new Xcode or a new TalkOver gets a folder of its own, so it builds once, on the first walk, in 5 to 10 seconds. npm packs every file with the date 1985, but `npm install` and `npx` give the files the time of the install (checked with npm 10.9 and 11.19 on a packed tarball). So the first walk after an install builds, and later walks do not: the build's stamp is newer than the sources. A new install of the same version builds once more, in the same folder. Homebrew and `install.sh` keep their folder under `$(getconf DARWIN_USER_CACHE_DIR)talkover`. A clone (a `.git` next to `ios/`, also with `examples/jest` linked to it) sets no `TALKOVER_BUILD_DIR` and builds in its own `ios/build`, as `run.sh` does: an edited runner never lands in the folder of a published version.

`talkover cache clear` removes `~/Library/Caches/talkover/` and names the folder it removed.

### The command

- `talkover walk`, `audit`, `tree`, `turn` and `diff` go to `bin/talkover`, with stdin, stdout and stderr passed through, so the lines are byte for byte those of `run.sh`. The exit code is `run.sh`'s; a signal becomes 128+n.
- `talkover doctor` is `run.sh doctor`: its `xcode`, `runtime` and `runner` checks show Xcode, the runtimes and whether the cache folder holds a build.
- `talkover cache clear`, `talkover --version` (the package version) and `talkover --help` (the commands, the flags, the exit codes and a link to the docs) are handled in Node.
- `--verbose` (any command that runs the runner): xcodebuild's output also goes to stderr, read from the log file that `run.sh` names on stderr ("Output of xcodebuild: …"). Without it, a build shows only the line `run.sh` prints today: "Building the runner first, in …".
- Before it starts `run.sh`, the guard checks macOS, `xcodebuild -version` (27.2 or later, compared as numbers) and `xcrun simctl list runtimes -j` (an iOS runtime of 27.2 or later). On a failure it prints one sentence and the link https://jeltehomminga.github.io/talkover/quick-start/, and exits 2. No stack trace from the command at all: an unexpected error prints its message only, `--verbose` adds the stack. The oldest version comes from the `oldest=` line of `run.sh`, so there is only one place to change it; a test checks that the Node side reads it.

### The JavaScript API

```ts
import { walk, walkAll, type Utterance } from 'talkover';

for await (const stop of walk({ bundleId: 'com.apple.Preferences', maxSteps: 12, signal })) {
  console.log(stop.index, stop.utterance);
}
const stops: Utterance[] = await walkAll({ bundleId: 'com.apple.Preferences', udid });
```

- Options: `bundleId` (required), `udid`, `maxSteps`, `maxRepeats`, `maxSilent`, `pause`, `pictures`, `signal`, `verbose`.
- `walk()` yields one `Utterance` per `step` line: `index`, `utterance` (the text, or `null` when VoiceOver said nothing), `possiblyTruncated`, `moved`, `ring` (the frame of VoiceOver's ring around the element, in points, or `null`), `repeat`, `seconds`, `picture`, and `timestamp` (an ISO time, when the line arrived). Apple's service gives no element ids, so there are none. `stay` lines are not yielded.
- An `end` line with `reason: "error"`, a non-zero exit or a missing `end` line makes the iterator throw a `TalkOverError` with the message from stderr and an `exitCode` (2 for not ready).
- Abort, a `break` out of the loop, or a throw inside it: the engine sends `run.sh` SIGINT, which stops the runner as Ctrl+C does, waits until `run.sh` has turned VoiceOver off and ended, then rejects with an `AbortError` (or ends the loop). Ctrl+C in a terminal reaches `run.sh` too, which does the same; when the Node process is killed outright, `run.sh` sees its caller go and stops by itself.
- The types `Utterance`, `WalkOptions` and `TalkOverError` are exported.

## Tests

- **Unit** (`npm test`, no simulator): the command's arguments, the cache path, the guard with fakes of `xcodebuild` and `xcrun` in front of `PATH` (as `ios/test-run.sh` does it), `cache clear`, the line parser, abort and cleanup against a fake `run.sh`, and the list of packed files.
- **`ios/test-run.sh`**: the new `run.sh` behaviour above, next to the 144 checks of today.
- **e2e**, only with `TALKOVER_E2E=1` and `TALKOVER_UDID` set: `walk()` of Settings, aborted after 3 stops; the first stop says "Settings", the loop throws an `AbortError`, and VoiceOver is off afterwards. A real walk: VoiceOver speaks aloud.
- **`examples/jest`**: a Jest test that walks Settings with `walkAll()` and `maxSteps: 5`, and checks the first stop and that every stop has words, skipped unless `TALKOVER_E2E=1`. Plain CommonJS with `require('talkover')`, without `--experimental-vm-modules`: Jest loads packages with `require`, and refuses an ES module there unless that flag is set.
- **CommonJS build** (`npm test`): `require('talkover')` gives the build in `dist/cjs`, `walkAll()` through it against the fake `run.sh`, and a TypeScript check of a `.cts` file that requires the package.

## CI and release

- `ci.yml` gets a job **npm package** on the same macOS runner as the runner job: Node 22, `npm ci`, `npm run build`, `npm test`, `npm pack --dry-run`.
- `release.yml`: the first job also checks `package.json`'s version against the tag. A new job `npm` (on `xcode-27`, the GitHub-hosted Mac of CI; needs `release`, `permissions: contents: read, id-token: write`) sets up Node 24 with `registry-url: https://registry.npmjs.org`, checks that npm is 11.5.1 or later, runs `npm ci` and `npm test`, and runs `npm publish`. Trusted publishing (OIDC) adds provenance on its own; there is no `NPM_TOKEN`. When that version is on npm already, the job says so and succeeds without publishing.
- `package.json`'s `repository.url` must match `https://github.com/jeltehomminga/talkover` exactly, or npm refuses the provenance.

**The first publish is by hand.** npm sets up a trusted publisher only for a package that already exists (`npm trust` says so; npmjs.com shows the setting on the package's own page), and a new trusted publisher must publish within 2 days. So 0.8.0 goes up once with `npm publish` from the maintainer's Mac, from the tagged commit, without provenance. Then the maintainer adds the trusted publisher on npmjs.com, and turns on "Require two-factor authentication and disallow tokens", shortly before tagging 0.8.1. Releases from 0.8.1 on come from CI, with provenance. `RELEASING.md` gets these steps.

## Docs

- README: the npx quick start at the top of the quick start, a line with the requirements, and a part on the JavaScript API.
- The site: `quick-start.md` and the install tabs of `index.mdx` get npm; a new page on the JavaScript API; the React Native recipe shows `npx talkover walk` and the Jest example; every place that names exit codes gets 2.
- `skills/talkover/SKILL.md`: `npx talkover` as a way to find TalkOver, and exit 2 from `doctor`.
- `AGENTS.md` (the layout and commands), `CONTRIBUTING.md` (`npm ci`, `npm test`), `RELEASING.md` (the version in `package.json`, the npm steps), `CHANGELOG.md` under `[Unreleased]`.

## Out of scope

Publishing, tags, pushes and npmjs.com settings (the maintainer does them); a scoped name or an org; a Windows or Linux build; changing what the Swift runner writes.
