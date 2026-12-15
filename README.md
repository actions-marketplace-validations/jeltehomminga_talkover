# TalkOver

TalkOver walks an iOS app in the Simulator with real VoiceOver and writes down what VoiceOver says at every stop, as JSON lines.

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

The text of stop 2 ends inside a word. It is 64 characters long, where VoiceOver sometimes cuts a text, so its line says `"possiblyTruncated":true`. All 13 stops, with the command and the JSON lines, are in [the Settings example](examples/settings/transcript.md).

## Quick start

On a Mac with Xcode 27.2 and a booted iPhone simulator with iOS 27.2:

```sh
git clone https://github.com/jeltehomminga/talkover && cd talkover
UDID=$(xcrun simctl list devices booted | grep -m1 -oE '[0-9A-F-]{36}') && xcrun simctl launch "$UDID" com.apple.Preferences
ios/run.sh walk --udid "$UDID" --bundle-id com.apple.Preferences --max-moves 12 --pictures settings-walk
```

The second line opens Settings: TalkOver reads the app on the screen and does not start it. The walk takes about a minute the first time, because it builds its runner first. VoiceOver speaks out loud on your Mac while it walks. Each stop is one JSON line on stdout, and its screenshot goes to `settings-walk/`. Nothing else to install: `zsh`, `jq`, `lockf` and `perl` come with macOS.

## Limits

- **Simulator only.** No walks on a device.
- **macOS only, with Xcode 27.2 and iOS 27.2.** On iOS 27.0, VoiceOver breaks after it was turned off and on.
- **It plays aloud.** VoiceOver speaks through the Mac's sound during every walk.
- **Text can be cut at 64 characters.** VoiceOver sometimes cuts a text there; such a line has `"possiblyTruncated":true`.
- **VoiceOver sometimes gets stuck on screens that scroll**, and the walk ends before the end of the screen.
- **One walk per simulator at a time.** Walks on two simulators at once work.
- **Tried on the iPhone 18 Pro simulator only**, upright.
- **Evidence, not a verdict.** TalkOver writes down what VoiceOver said. Whether that is right for your app is for a person, or the tool that reads the lines, to judge.

## Commands

```sh
ios/run.sh walk  --udid <udid> --bundle-id <id> [--max-repeats n] [--max-silent n] [--max-moves n] [--pictures folder]
ios/run.sh audit --udid <udid> --bundle-id <id> [--kinds contrast,hitRegion]
ios/run.sh tree  --udid <udid> --bundle-id <id>
ios/run.sh turn  --udid <udid> --orientation portrait|landscape
```

A walk gives what VoiceOver says. An audit runs Apple's accessibility audit, a tree dumps the accessibility tree as XCUITest sees it, and a turn turns the simulator. stdout has only JSON lines; messages go to stderr. Exit 0 when the command ran, 1 when it could not. VoiceOver is off after every command.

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
- Recipes: [React Native](https://jeltehomminga.github.io/talkover/recipes/react-native/), [SwiftUI](https://jeltehomminga.github.io/talkover/recipes/swiftui/), [UIKit](https://jeltehomminga.github.io/talkover/recipes/uikit/), [an AI agent](https://jeltehomminga.github.io/talkover/recipes/ai-agent/)
- [EN 301 549](https://jeltehomminga.github.io/talkover/en-301-549/): what a transcript is evidence for
- [Limits](https://jeltehomminga.github.io/talkover/limits/)
- [FAQ](https://jeltehomminga.github.io/talkover/faq/)
- [Accessibility of the site](https://jeltehomminga.github.io/talkover/accessibility/)

## Layout

```
ios/run.sh                 the command
ios/test-run.sh            the checks without a simulator
ios/tests/main.swift       the checks of the ring, the end of a walk and the lines
ios/TalkOver.xcodeproj     the UI-test bundle dev.talkover.runner
ios/TalkOverRunner/        its Swift files
examples/settings/         a walk of Apple's Settings app
```

## Related tools

Each of these goes its own way with screen readers in tests. Thanks to the people who make them.

- [VOFocus](https://github.com/marybm-dev/vofocus) also drives real VoiceOver through Apple's `XCUIVoiceOverService`, on a Simulator or a device. It checks focus order, focus that the app moves, announcements and the rotor, from a CLI or an MCP server.
- [aloud](https://github.com/IRS-Public/aloud) collects accessibility evidence for Android, iOS and the web: screen reader transcripts, checks, screenshots, reports and a draft OpenACR. Its Android transcripts come from real TalkBack; on iOS they are computed, with real VoiceOver as an option.
- [Guidepup](https://www.guidepup.dev/) drives NVDA on Windows, Orca on Linux and VoiceOver on macOS with one API, from Jest, Playwright or a plain script.

## Contributing

Help is welcome. [CONTRIBUTING.md](CONTRIBUTING.md) says how to build, test and sign off your commits. Everyone here follows the [code of conduct](CODE_OF_CONDUCT.md). Report a security problem privately, as [SECURITY.md](SECURITY.md) says, and not in an issue. Who looks after TalkOver: [MAINTAINERS.md](MAINTAINERS.md). What changed: [CHANGELOG.md](CHANGELOG.md). What comes next: [ROADMAP.md](ROADMAP.md).

## License

Apache License 2.0. See [LICENSE](LICENSE).
