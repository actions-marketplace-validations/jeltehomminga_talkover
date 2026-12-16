# A walk of Apple's Settings app

What VoiceOver said, stop by stop, when TalkOver walked the first screen of the Settings app. The text is as VoiceOver said it, with its spaces and its cuts.

## What VoiceOver said

1. Settings Heading
2. Apple Account , Sign in to access your iCloud data, the App Stor
3. General Button
4. Accessibility Button
5. Action Button Button
6. Appearance Button
7. Camera Button
8. Home Screen & App Library Button
9. Search Button
10. Siri Button
11. StandBy Button
12. Screen Time Button
13. Passcode Button

The walk ended at the limit of 12 moves forward (`"reason":"limit"`), after 13 stops: the first element and 12 moves.

## What to see in it

- **Stop 2 is cut off.** The text is exactly 64 characters long and stops inside a word, "App Stor". The text that VoiceOver gives a test is sometimes cut there, so the line has `"possiblyTruncated":true`.
- **Stop 5 says "Button" twice.** The row is called Action Button, and VoiceOver adds the role.
- **Stop 12 has `"moved":null`.** The list scrolled to bring Screen Time into view. The screen changed, so the screenshots cannot tell whether VoiceOver moved.

## Listen

[`settings-walk.m4a`](settings-walk.m4a) is the sound of the same walk as `lines.jsonl`: 32 seconds, AAC, recorded from the Mac's sound while the walk ran. The walk was run with `--pause 7`, so that VoiceOver finished every stop before the next move. Then every silence between two stops was shortened to 0.6 seconds, and "VoiceOver on" and "VoiceOver off" were left out; the words are as VoiceOver said them, at its speed.

Stop 2 is heard in full, in 6.6 seconds: "Apple Account, Sign in to access your iCloud data, the App Store, Apple services, and more". Its text in `lines.jsonl` ends at "App Stor": the cut is in the text that a test gets, not in what VoiceOver says.

## How it was made

On 2026-12-16, with TalkOver 0.6.0 and `--pause`, Xcode 27.2 and an iPhone 18 Pro simulator with iOS 27.2:

```sh
bin/talkover walk --udid "$UDID" --bundle-id com.apple.Preferences --max-moves 12 --pause 7 --pictures settings-walk
```

[`lines.jsonl`](lines.jsonl) holds the JSON lines of this walk as `run.sh` wrote them, one per line. Four earlier walks, three without `--pause` (one of them with the Mac's sound muted) and one with `--pause 2`, gave the same 13 texts; only `seconds` differs a little from walk to walk, and it leaves the pause out. Each `step` line names its screenshot in `picture`; the pictures are not in the repo.
