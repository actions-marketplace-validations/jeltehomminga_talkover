# AGENTS.md

TalkOver drives real VoiceOver in the iOS Simulator and prints what it says, as JSON lines. This file is for agents that change TalkOver itself. To use TalkOver, read `skills/talkover/SKILL.md` and `bin/talkover --help`.

## Commands

- `ios/test-run.sh`: the checks, without a simulator, in under a minute. Run it before every commit. It exits 0 when every check says `ok`; a `FAIL` line shows the stderr of what failed.
- `tests/action-test.sh`: the checks of the GitHub Action's script, with a fake talkover, in a second. Run it next to `ios/test-run.sh` before every commit.
- `bin/talkover doctor`: whether this Mac can run a real walk. It changes nothing.
- The site, in `docs/`, with the Node version of `docs/.node-version`: `npm ci`, `npm run build`, `npm run check:a11y`, `npm run check:schema`.
- A real walk needs a booted simulator with iOS 27.2 or later, and VoiceOver speaks aloud on the Mac. Ask the user before you run one, and use only a simulator they name.

## Layout

```
bin/talkover               the command; hands diff to lib/diff.zsh, the rest to ios/run.sh
lib/diff.zsh               talkover diff: compares two walks, with zsh and jq only, nothing of iOS
action.yml                 the GitHub Action, which walks and compares; its steps are lib/action.sh
lib/action.sh              the steps of the action: doctor, the walk, talkover diff, the job summary (bash)
ios/run.sh                 walk, audit, tree, turn, doctor and --help (zsh)
ios/test-run.sh            the checks, with fakes of xcodebuild, xcrun and the others (bash)
ios/tests/main.swift       the checks of the ring, the end of a walk and the lines
tests/diff/                the lines test-run.sh expects of diff, also checked by check:schema
tests/action-test.sh       the checks of lib/action.sh, with a fake talkover
ios/TalkOver.xcodeproj     the UI-test bundle dev.talkover.runner
ios/TalkOverRunner/        the Swift UI-test runner that drives VoiceOver
schema/walk.schema.json    the JSON Schema of a walk's lines
schema/diff.schema.json    the JSON Schema of the lines of talkover diff
docs/src/content/docs/     the pages of the site (Astro Starlight)
examples/settings/         a recorded walk of Apple's Settings app, as text and as sound
skills/talkover/SKILL.md   the Agent Skill for people who use TalkOver
.claude-plugin/            the Claude Code plugin and marketplace that carry the skill
.github/workflows/         CI, the site, and release.yml: a GitHub Release from a pushed tag v*.*.*
packaging/homebrew/        the source of the formula in the tap jeltehomminga/homebrew-tap
install.sh                 installs a release into ~/.local, for a Mac without Homebrew
RELEASING.md               the steps of a release, in order
```

## Rules

- `run.sh` is zsh on purpose: bash cannot trap a signal that was ignored at its start. Use only what macOS ships (zsh, bash 3.2, jq, lockf, perl). Add no dependencies.
- stdout carries only JSON lines, except the text of `--help`; every message goes to stderr.
- Every line starts with `type`, then `schemaVersion`, then its fields in the order of `json-output.md`. Raise `schemaVersion` when a field is renamed or removed, or changes its type or meaning; a new field does not raise it.
- A change to the lines also changes `docs/src/content/docs/json-output.md`, and `schema/walk.schema.json` for a walk's lines or `schema/diff.schema.json` for those of `diff`. A change to what a command prints also goes into the docs and under `[Unreleased]` in `CHANGELOG.md`.
- Xcode 27.2 or later and iOS 27.2 or later, compared as numbers (27.10 is later than 27.9); a later major version passes too. The oldest is one variable at the top of `ios/run.sh`. Tried on Xcode 27.2 and 27.3, with iOS 27.2; iOS 27.3 not yet. The recorded walks in `examples/` and `docs/src/data/` ran on 27.2: keep them as they were recorded.
- Android TalkBack is on the roadmap, for later, with the same JSON lines. Where a name or a field can be neutral, keep it free of iOS.
- Every source file starts with the two SPDX lines of its neighbours.
- Sign off every commit: `git commit -s` (see `CONTRIBUTING.md`).
- TalkOver reports and does not judge. No text may say that an app "is accessible" or "conforms".
- Docs: alt text on every picture, real headings, links that say where they go, plain words.
- No private data from a real app in examples, tests or issues: names, labels, screenshots.
