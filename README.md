# TalkOver

TalkOver walks an iOS app in the Simulator with real VoiceOver and writes down what VoiceOver says at every stop, as JSON lines. It is for iOS developers and testers who want to know what VoiceOver says in their app, and in which order, without walking it by hand, and for the scripts, CI jobs and AI agents that check it for them. It reports and does not judge.

## What VoiceOver said

The first 8 stops of a walk of Apple's Settings app, as VoiceOver said them:

1. Settings Heading
2. Apple Account , Sign in to access your iCloud data, the App Stor
3. General Button
4. Accessibility Button
5. Action Button Button
6. Appearance Button
7. Camera Button
8. Home Screen & App Library Button

The text of stop 2 ends inside a word. It is 64 characters long, where the text that VoiceOver gives a test is sometimes cut, so its line says `"possiblyTruncated":true`. All 13 stops, with the command and the JSON lines, are in [the Settings example](examples/settings/transcript.md).

To hear them, [a recording of this walk](examples/settings/settings-walk.m4a) gives VoiceOver's voice at all 13 stops in 32 seconds, stop 2 in full; the words are above, and all 13 in the example.

## Quick start

On a Mac with Xcode 27.2 or later and a booted iPhone simulator with iOS 27.2 or later, install TalkOver with [Homebrew](https://brew.sh), then walk Apple's Settings app:

```sh
brew trust --formula jeltehomminga/tap/talkover && brew install jeltehomminga/tap/talkover
UDID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F-]{36}') && xcrun simctl launch "$UDID" com.apple.Preferences
talkover walk --udid "$UDID" --bundle-id com.apple.Preferences --max-moves 12 --pictures /tmp/settings-walk
```

Homebrew 7 installs a formula from a tap outside Homebrew only once you trust it; the first line trusts this one formula and nothing else. The second line takes the first booted simulator and opens Settings on it: TalkOver reads the app on the screen and does not start it. With more than one booted simulator, set `UDID` to the one with iOS 27.2 or later. The walk takes about a minute, and the first run also builds the runner. VoiceOver speaks out loud on your Mac while it walks. Each stop is one JSON line on stdout, between a `start` and an `end` line, and the screenshots go to `/tmp/settings-walk/`. Nothing else to install: `zsh`, `jq`, `lockf` and `perl` come with macOS.

When something does not work, run `talkover doctor --udid "$UDID"` first. It checks this Mac, Xcode, the simulator and the tools in a second or two, says what to fix, and changes nothing.

Without Homebrew, `install.sh` puts a release in `~/.local/share/talkover/<version>` and links `~/.local/bin/talkover` to it. It checks the release's sha256 and asks for no sudo. Read it before it runs:

```sh
curl -fsSLO https://raw.githubusercontent.com/jeltehomminga/talkover/main/install.sh
less install.sh
bash install.sh    # the latest release; bash install.sh --version v0.7.0 for another
```

A clone also runs as it is, with `bin/talkover` in place of `talkover`: `git clone https://github.com/jeltehomminga/talkover`. A clone builds the runner in `ios/build`. An install builds it in a folder under `$(getconf DARWIN_USER_CACHE_DIR)talkover`, one for each installed version; delete the folder of a version you removed.

## Use it with an AI agent

An agent with a shell can run TalkOver and read the lines. Three things help it:

- **The Agent Skill**, [`skills/talkover/SKILL.md`](skills/talkover/SKILL.md): when TalkOver fits, `doctor` first, the walk, how to read the lines, and the cautions. In Claude Code, add this repo as a plugin marketplace and install the plugin:

  ```
  /plugin marketplace add jeltehomminga/talkover
  /plugin install talkover@talkover
  ```

  Other agents that read Agent Skills can use the folder `skills/talkover/`.
- **The JSON Schema** of a walk's lines, [`schema/walk.schema.json`](schema/walk.schema.json), and `schemaVersion` on every line.
- **`bin/talkover --help`**: every command, three examples and the exit codes.

The [AI agent recipe](https://jeltehomminga.github.io/talkover/recipes/ai-agent/) has instructions to paste into an agent's instructions file.

## Limits

- **Simulator only.** No walks on a device.
- **macOS only, with Xcode 27.2 or later and iOS 27.2 or later.** Tried on Xcode 27.2 and 27.3, with iOS 27.2; iOS 27.3 not yet. On iOS 27.0, VoiceOver breaks after it was turned off and on; 27.1 was never tried.
- **It plays aloud.** VoiceOver speaks through the Mac's sound during every walk. With the sound muted you hear nothing, and the walk gives the same text.
- **Text can be cut at 64 characters.** The text that VoiceOver gives a test is sometimes cut there. Every text of exactly 64 UTF-16 units gets `"possiblyTruncated":true`, because TalkOver cannot tell a cut text from one of that length.
- **VoiceOver sometimes gets stuck on screens that scroll**, and the walk ends before the end of the screen.
- **One run per simulator at a time**: a walk, an audit, a tree or a turn. Runs on two simulators at once work.
- **No other UI test during a run** on the same simulator, and no tool that can restart `testmanagerd`.
- **Tried on the iPhone 18 Pro simulator only**, upright. The ring is found at 3 pixels per point only.
- **Evidence, not a verdict.** TalkOver writes down what VoiceOver said. Whether that is right for your app is for a person, or the tool that reads the lines, to judge.

## Commands

```sh
ios/run.sh walk  --udid <udid> --bundle-id <id> [--max-repeats n] [--max-silent n] [--max-moves n] [--pause seconds] [--pictures folder]
ios/run.sh audit --udid <udid> --bundle-id <id> [--kinds contrast,hitRegion]
ios/run.sh tree  --udid <udid> --bundle-id <id>
ios/run.sh turn  --udid <udid> --orientation portrait|landscape
ios/run.sh doctor [--udid <udid>]
bin/talkover diff [--ring] <before.jsonl> <after.jsonl>
```

`bin/talkover` takes the same commands: `bin/talkover walk …`, `bin/talkover doctor`. `bin/talkover --help` prints them with three examples and the exit codes. `bin/talkover diff` compares the stops of two walks and needs no simulator: exit 0 when VoiceOver said the same, 1 when a stop was added, removed or changed, 2 when a file cannot be read or holds no walk. The [CI recipe](https://jeltehomminga.github.io/talkover/recipes/ci/) uses it to fail a job when VoiceOver says something else. In GitHub Actions, `uses: jeltehomminga/talkover@<commit>` walks and compares in one step, with a summary on the job's page. A walk gives what VoiceOver says. An audit runs Apple's accessibility audit, a tree dumps the accessibility tree as XCUITest sees it, a turn turns the simulator, and doctor checks whether this Mac can run them. stdout has only JSON lines, each with `"schemaVersion":1` right after its `type`; messages go to stderr. Exit 0 when the command ran to its end, also at a limit. Exit 1 when it could not run, ended with an error or was stopped. A signal during the checks or the build exits with 128 plus its number. VoiceOver is off after every command.

A walk moves on as soon as it has VoiceOver's text, often while VoiceOver is still speaking. To hear each stop to its end, give `--pause 2`, and the walk waits 2 seconds after each stop (any number from 0 to 10; 0 by default). The text is the same with or without it. A long text can still be cut off by the next move, as stop 2 in the recording above.

`run.sh` leaves the log of xcodebuild in a temp folder, and says its path on stderr. After a `kill -9` of `run.sh`, that folder also keeps `out.jsonl`, with the lines.

## The lock

One run per simulator at a time: `run.sh` holds a lock file per simulator while it runs. Another tool can take the same lock to keep TalkOver off a simulator, with the UDID in capitals:

```sh
lockf -k -t 0 "$(getconf DARWIN_USER_CACHE_DIR)/talkover-$UDID.lock" my-command
```

Keep `-k`, so that the file stays. `-t 0` gives up at once, with exit 75, when the lock is taken.

## Documentation

The full documentation is on [the TalkOver site](https://jeltehomminga.github.io/talkover/):

- [Quick start](https://jeltehomminga.github.io/talkover/quick-start/), and what to read in the output
- [How it works](https://jeltehomminga.github.io/talkover/how-it-works/): the walk, VoiceOver's ring, the lock
- [JSON output](https://jeltehomminga.github.io/talkover/json-output/): every line and field
- Recipes: [React Native](https://jeltehomminga.github.io/talkover/recipes/react-native/), [SwiftUI](https://jeltehomminga.github.io/talkover/recipes/swiftui/), [UIKit](https://jeltehomminga.github.io/talkover/recipes/uikit/), [an AI agent](https://jeltehomminga.github.io/talkover/recipes/ai-agent/), [CI](https://jeltehomminga.github.io/talkover/recipes/ci/)
- [EN 301 549](https://jeltehomminga.github.io/talkover/en-301-549/): what a transcript is evidence for
- [Related tools](https://jeltehomminga.github.io/talkover/related-tools/): VOFocus, aloud and Guidepup next to TalkOver
- [Limits](https://jeltehomminga.github.io/talkover/limits/)
- [FAQ](https://jeltehomminga.github.io/talkover/faq/)
- [Accessibility of the site](https://jeltehomminga.github.io/talkover/accessibility/)

## Layout

```
bin/talkover               the command, which hands diff to lib/diff.zsh and the rest to ios/run.sh
lib/diff.zsh               talkover diff, which compares two walks (zsh and jq, no simulator)
action.yml                 the GitHub Action, which walks and compares; its steps are lib/action.sh
lib/action.sh              the steps of the action: doctor, the walk, talkover diff, the job summary (bash)
ios/run.sh                 the walk, the other commands and doctor
ios/test-run.sh            the checks without a simulator
ios/tests/main.swift       the checks of the ring, the end of a walk and the lines
ios/TalkOver.xcodeproj     the UI-test bundle dev.talkover.runner
ios/TalkOverRunner/        its Swift files
examples/settings/         a walk of Apple's Settings app, as text and as sound
schema/walk.schema.json    the JSON Schema of a walk's lines
schema/diff.schema.json    the JSON Schema of the lines of talkover diff
tests/diff/                the lines that ios/test-run.sh expects of talkover diff
tests/action-test.sh       the checks of lib/action.sh, with a fake talkover
docs/                      the site
skills/talkover/SKILL.md   the Agent Skill, for AI agents that run TalkOver
.claude-plugin/            the Claude Code plugin and marketplace that carry the skill
AGENTS.md                  for AI agents that change TalkOver
```

## Related tools

Each of these goes its own way with screen readers in tests. Thanks to the people who make them. How they compare, and what TalkOver does not do: [Related tools](https://jeltehomminga.github.io/talkover/related-tools/).

- [VOFocus](https://github.com/marybm-dev/vofocus) also drives real VoiceOver through Apple's `XCUIVoiceOverService`, on a Simulator or a device. It checks focus order, focus that the app moves, announcements and the rotor, from a CLI or an MCP server.
- [aloud](https://github.com/IRS-Public/aloud) collects accessibility evidence for Android, iOS and, as an experiment, the web: screen reader transcripts, checks, screenshots, reports and a draft OpenACR. Its Android transcripts come from real TalkBack; on iOS they are computed, with real VoiceOver as an option.
- [Guidepup](https://www.guidepup.dev/) drives NVDA on Windows, Orca on Linux and VoiceOver on macOS with one API, from Jest, Playwright or a plain script.

## Contributing

Help is welcome. [CONTRIBUTING.md](CONTRIBUTING.md) says how to build, test and sign off your commits. Everyone here follows the [code of conduct](CODE_OF_CONDUCT.md). Report a security problem privately, as [SECURITY.md](SECURITY.md) says, and not in an issue. Who looks after TalkOver: [MAINTAINERS.md](MAINTAINERS.md). What changed: [CHANGELOG.md](CHANGELOG.md). What comes next: [ROADMAP.md](ROADMAP.md).

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
