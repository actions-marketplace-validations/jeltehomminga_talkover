---
title: JSON output
description: Every line TalkOver prints, every field with its type and meaning, and the exit codes.
---

TalkOver prints JSON lines: one JSON object per line, on stdout. Nothing else goes to stdout, so you can pipe it straight into `jq` or your own reader. Messages for people, and the path of xcodebuild's log, go to stderr.

- Every line has a `type`, and right after it a `schemaVersion`. The keys come in the same order every time: `type`, `schemaVersion`, then the order of the tables below, which leave `schemaVersion` out.
- `schemaVersion` is the number `1`. It goes up when a field is renamed or removed, or changes its type or meaning. A new field can come without it, so skip the keys you do not know.
- Frames and seconds are numbers with at most two decimals. A frame is in points, from the top left of the screen: `{"x":16,"y":168,"width":370,"height":90.33}`.
- The lines arrive one by one while the command runs, and each one arrives whole.
- Every command writes a `start` line first and an `end` line last. When there is no `end` line, the runner or xcodebuild ended early, and the exit code is 1. `doctor` is the one exception: it starts no runner, and writes no `start` line.

The lines of a walk are also described as a JSON Schema (draft 2020-12), in `schema/walk.schema.json` in the repo. `npm run check:schema` in `docs/` checks the recorded walk of Settings against it. The schema allows keys it does not list, so a line with a new field still fits it; `check:schema` holds TalkOver's own lines to the listed fields.

## start

```json
{"type":"start","schemaVersion":1,"runner":"0.6.0","xcode":"27.2","ios":"27.2","bundleId":"com.apple.Preferences"}
```

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"start"` |
| `runner` | string | The version of the runner |
| `xcode` | string | The version of Xcode. `run.sh` accepts only `27.2` |
| `ios` | string | The version of iOS in the simulator, as the runner reads it |
| `bundleId` | string | The app. Not on a turn, which needs no app |

## A walk

Some lines of a walk of Apple's Settings app, run with `--max-moves 12 --pictures <folder>`. Steps 3 to 11 are left out here:

```json
{"type":"start","schemaVersion":1,"runner":"0.6.0","xcode":"27.2","ios":"27.2","bundleId":"com.apple.Preferences"}
{"type":"step","schemaVersion":1,"index":1,"utterance":"Settings Heading","possiblyTruncated":false,"moved":false,"ring":{"x":16,"y":119.67,"width":133,"height":40.67},"seconds":2.29,"picture":"001.png"}
{"type":"step","schemaVersion":1,"index":2,"utterance":"Apple Account , Sign in to access your iCloud data, the App Stor","possiblyTruncated":true,"moved":true,"ring":{"x":16,"y":168,"width":370,"height":90.33},"seconds":0.51,"picture":"002.png"}
{"type":"step","schemaVersion":1,"index":12,"utterance":"Screen Time Button","possiblyTruncated":false,"moved":null,"ring":{"x":16,"y":400,"width":370,"height":52},"seconds":0.51,"picture":"012.png"}
{"type":"step","schemaVersion":1,"index":13,"utterance":"Passcode Button","possiblyTruncated":false,"moved":true,"ring":{"x":16,"y":487,"width":370,"height":52},"seconds":0.51,"picture":"013.png"}
{"type":"end","schemaVersion":1,"reason":"limit","steps":13}
```

### step

One for the first element, then one for every move forward after which VoiceOver was in another place, or the screen could not show where it was.

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"step"` |
| `index` | number | Counts the `step` lines, from 1 |
| `utterance` | string or null | What VoiceOver said, unchanged. `null` when it said nothing |
| `possiblyTruncated` | boolean | Only when `utterance` is a string. `true` when the text is exactly 64 UTF-16 units long: VoiceOver sometimes cuts a text off there |
| `error` | string | Only when `utterance` is `null`: `"noSpeech"`, Apple's name for silence |
| `repeat` | number | Only when `moved` is `null` and the text is the same as on the line before: 1 the first time, then 2, and so on |
| `moved` | boolean or null | `true`: VoiceOver is in another place. `false`: the ring and the screen are the same. `null`: the screen cannot show it, for instance after a scroll. On step 1 it is `false` or `null`, because step 1 comes from the last move back |
| `ring` | object or null | The frame of the element that VoiceOver's ring is around. `null` when there is no ring, when it is not clear which shape is VoiceOver's, when the Caption Panel covers its lower side, or on a screen that is not 3 pixels per point or is turned |
| `seconds` | number | How long Apple's call took. For information only: nothing is decided with it |
| `picture` | string | Only with `--pictures`: the file with the screenshot after this move, `"001.png"`, `"002.png"` and so on. The folder also gets `before.png`, the screen before VoiceOver came on |

A line has either `possiblyTruncated` or `error`, never both. How `moved` and `ring` are found is on [How it works](/talkover/how-it-works/).

### stay

A move forward after which VoiceOver was still in the same place. It has the fields of a `step` except `index` and `repeat`, and `moved` is always `false`. With `--pictures` it has a `picture` too.

The walk of Settings has no `stay` line: it ended at its limit before VoiceOver reached the last element.

### end of a walk

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"end"` |
| `reason` | string | `"stayed"`, `"repeat"`, `"silent"`, `"limit"` or `"error"`. What each one means: [how a walk ends](/talkover/how-it-works/#how-a-walk-ends) |
| `message` | string | Only with `"error"`: what went wrong, for instance `"The walk was stopped."` |
| `steps` | number | The number of `step` lines without `repeat`. After an error, the number so far |

## An audit

One `issue` line for every issue that Apple finds, one `error` line for every kind that could not run, then the `end` line. The kinds are `contrast`, `elementDetection`, `hitRegion`, `sufficientElementDescription`, `dynamicType`, `textClipped` and `trait`. They run one at a time, in the order of `--kinds`.

### issue

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"issue"` |
| `kind` | string | The kind that was running |
| `summary` | string | Apple's `compactDescription`, unchanged |
| `detail` | string | Apple's `detailedDescription`, unchanged |
| `element` | object or null | The element that Apple names. `null` when it names none |

The `element` object has these fields. Each one is `null` when it cannot be read, for instance because the element is gone:

| Field | Type | Meaning |
|---|---|---|
| `type` | string or null | Apple's name for the `XCUIElement.ElementType`, such as `"button"`, `"staticText"` or `"other"`. `null` for a type that has no name in the runner's list |
| `label` | string or null | As XCUITest gives it, `""` when empty |
| `identifier` | string or null | As XCUITest gives it, `""` when there is none |
| `frame` | object or null | In points. Also `null` when Apple gives a frame without finite numbers |

### error

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"error"` |
| `kind` | string | The kind that could not run |
| `message` | string | Apple's message |

The other kinds still run.

### end of an audit

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"end"` |
| `reason` | string | `"done"`: every kind ran. `"incomplete"`: some kinds ran, and the `error` lines name the others. `"error"`: the audit broke off |
| `message` | string | Only with `"error"` |
| `issues` | number | The number of `issue` lines |
| `seconds` | object | How long each kind that ran took, in seconds, with the kinds in alphabetical order. `{}` when none ran |

The audit breaks off with `"error"` when no kind could run, and also when it was stopped, when the app was not running or left the front, or when VoiceOver did not go off. The `issue` lines before it are then not all there are.

## A tree dump

One `tree` line, `{"type":"tree","schemaVersion":1,"root":{…}}`, holds the whole tree. `root` is the application, and every element in it has these fields:

| Field | Type | Meaning |
|---|---|---|
| `type` | string or null | Apple's name for the `XCUIElement.ElementType`, as in an audit. `null` for a type that has no name in the runner's list |
| `identifier` | string | As XCUITest gives it, `""` when empty. The `testID` in React Native, the `accessibilityIdentifier` in UIKit |
| `label` | string | As XCUITest gives it, `""` when empty |
| `value` | string or null | As text, whatever its type in XCUITest. `null` when there is none |
| `placeholder` | string or null | Apple's `placeholderValue`. `null` when there is none |
| `title` | string | As XCUITest gives it, `""` when empty |
| `frame` | object or null | In points. `null` when Apple gives a frame without finite numbers |
| `enabled` | boolean | As XCUITest gives it |
| `selected` | boolean | As XCUITest gives it |
| `hasFocus` | boolean | As XCUITest gives it. It does not follow VoiceOver: it stays `false` for every element |
| `children` | array | The elements inside, with the same fields, in XCUITest's order |

### end of a tree dump

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"end"` |
| `reason` | string | `"done"` or `"error"` |
| `message` | string | Only with `"error"` |
| `elements` | number | The number of elements in the tree. `0` when there was no snapshot |
| `seconds` | number or null | How long the snapshot took. `null` when there was none |

## A turn

The `start` line has no `bundleId`. Then comes the `end` line:

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"end"` |
| `reason` | string | `"done"` |
| `orientation` | string | What you asked for: `"portrait"` or `"landscape"` |
| `was` | string | The orientation before: `"portrait"`, `"landscape"` (either side) or `"other"`. A simulator that was never turned says `"other"` |

For an orientation it does not know, the runner writes `"error"` with a `message`, and no `orientation` or `was`. `run.sh` refuses such a value before it starts the runner.

## doctor

`bin/talkover doctor [--udid <udid>]`, the same as `ios/run.sh doctor`, checks whether this Mac can walk, in a second or two. It changes nothing, starts no runner and does not hold the lock. It writes one `check` line per check, then an `end` line:

```json
{"type":"check","schemaVersion":1,"name":"xcode","ok":true,"detail":"Xcode 27.2"}
{"type":"check","schemaVersion":1,"name":"simulator","ok":false,"detail":"Simulator 00000000-0000-0000-0000-000000000000 is not booted or does not exist. simctl says: Invalid device: 00000000-0000-0000-0000-000000000000","fix":"Boot a simulator with iOS 27.2 (xcrun simctl boot <udid>) and give its UDID. xcrun simctl list devices shows them."}
{"type":"end","schemaVersion":1,"ok":false,"checks":10,"failed":["simulator"]}
```

### check

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"check"` |
| `name` | string | Which check, see below |
| `ok` | boolean | `false` when this keeps TalkOver from running |
| `detail` | string | What it found |
| `fix` | string | Only when `ok` is `false`: what to do, in plain words |

The checks, in this order:

| `name` | Checks |
|---|---|
| `macos` | That this is macOS, and which version |
| `zsh`, `jq`, `lockf`, `perl` | That `run.sh` finds them. They come with macOS, `jq` since macOS 15 |
| `xcode` | That the selected Xcode is 27.2 |
| `runtime` | That the iOS 27.2 simulator runtime is installed |
| `simulator` | With `--udid`: that this simulator is booted and has iOS 27.2. Without it: which booted simulators have iOS 27.2, and fails when none has |
| `lock` | That no run holds the lock of the simulator. Only with a simulator: the one of `--udid`, or the only booted one with iOS 27.2 |
| `voiceover` | Whether VoiceOver is on in that simulator. Information only: a walk and an audit turn it off first |
| `runner` | Whether the runner is built for these sources, or the next run builds it first. Information only |
| `sound` | Whether the Mac's sound is muted. Information only: a muted Mac still gives every text, and VoiceOver is only not heard |

### end of doctor

| Field | Type | Meaning |
|---|---|---|
| `type` | string | `"end"` |
| `ok` | boolean | `true` when every check passed |
| `checks` | number | The number of `check` lines |
| `failed` | array | The names of the checks that failed, `[]` when none did |

Exit 0 when every check passed, 1 otherwise. On stderr, every check that failed with its fix, and a line with the count.

## Exit codes

| Code | When |
|---|---|
| `0` | The command ran, and the `end` line has another reason than `"error"`. That includes a walk that ended at a limit, and an audit that is `"incomplete"`. `doctor`: every check passed. `--help`, `help` and `-h`, which print the usage, three examples and these codes on stdout |
| `1` | It could not start: a wrong option, another Xcode than 27.2, a simulator that is not booted or has no iOS 27.2, a lock that stayed taken for 5 seconds, a folder for `--pictures` that cannot be made, or a build that failed. Or the `end` line says `"error"`, also after a stop. Or there is no `end` line. Or VoiceOver was still on after `run.sh` tried to turn it off. `doctor`: a check failed |
| `128` + n | Signal n came during the checks or the build, before the runner started. `130` for SIGINT |

## stderr

`run.sh` writes its messages to stderr: the path of xcodebuild's log, `Building the runner first.` when it builds, why a run stopped or failed, and a note when an audit is incomplete.
