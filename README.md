# TalkOver

TalkOver drives VoiceOver in the iOS Simulator from the command line. It prints what VoiceOver says at every element, and where its ring is, as JSON lines. It can also dump the accessibility tree of the screen as XCUITest sees it, run Apple's accessibility audit, and turn the simulator.

It reports and does not judge: what the speech or the tree means is up to the tool that reads the lines.

## What it needs

- macOS with Xcode 27.2, and a booted simulator with iOS 27.2. On iOS 27.0, VoiceOver breaks after it was turned off and on. The version is one variable at the top of `ios/run.sh`.
- Nothing else: `zsh`, `jq`, `lockf` and `perl` come with macOS.
- The app has to be running, on the screen you want to read. TalkOver brings it to the front. It does not start it again, so the app keeps its screen.

Tried on the iPhone 18 Pro simulator only, upright. The ring is found at 3 pixels per point only.

## Commands

```sh
ios/run.sh walk  --udid <udid> --bundle-id <id> [--max-repeats n] [--max-silent n] [--max-moves n] [--pictures folder]
ios/run.sh audit --udid <udid> --bundle-id <id> [--kinds contrast,hitRegion]
ios/run.sh tree  --udid <udid> --bundle-id <id>
ios/run.sh turn  --udid <udid> --orientation portrait|landscape
```

| Option | Default | Meaning |
|---|---|---|
| `--udid` | | UDID of a booted simulator with iOS 27.2 |
| `--bundle-id` | | The app to walk, audit or dump. Not for `turn` |
| `--orientation` | | Turn: `portrait`, or `landscape`, always the same side, `landscapeLeft`: the camera on the left |
| `--max-repeats` | 2 | Walk: how often the same text may come again in a row before the walk ends. Counts only moves with `"moved":null` |
| `--max-silent` | 3 | Walk: how many moves in a row may give no speech before the walk ends. Counts only moves with `"moved":null` |
| `--max-moves` | 200 | Walk: the most moves forward |
| `--pictures` | | Walk: a folder that keeps the screenshots as PNG files, made when it is missing: `before.png` before VoiceOver comes on, and one for each `step` and `stay` line, named in its `picture` field. Pictures of an earlier walk with the same names are replaced, others stay. Without it no picture is written |
| `--kinds` | all seven | Audit: which kinds to run, with commas and without spaces: `contrast`, `elementDetection`, `hitRegion`, `sufficientElementDescription`, `dynamicType`, `textClipped`, `trait` |

- stdout has only JSON lines. The output of xcodebuild goes to a log file. Its path and all messages are on stderr.
- Exit 0 when the command ran, also when a walk ended at a limit or when only some kinds of an audit could run. Exit 1 when it could not run, ended with an error or was stopped. A signal during the checks or the build ends `run.sh` at once, with 128 plus the number of the signal.
- The first run builds the runner, in 5 to 8 seconds. It builds again when a source is newer than the build: `project.pbxproj`, the shared scheme or a file in `ios/TalkOverRunner/`. The build is in `ios/build/`, which is not in git.
- One run at a time per simulator: see "The lock". Runs on two simulators at the same time work.
- VoiceOver is off after every command, also when it was on before.
- Do not run another UI test on the simulator during a run, nor a tool that can restart `testmanagerd`. `axe describe-ui` can.
- `ios/test-run.sh` checks the runner without a simulator, in about 30 seconds: how the ring and the end of a walk are found, on drawn pictures, the form of the lines, and `run.sh` with fakes of Xcode's commands.

What stays behind: the app `dev.talkover.runner.xctrunner` on the simulator, the log in the temp folder, an empty lock file per simulator, and the pictures of a walk with `--pictures`. After an audit, also two models of Apple on the simulator, 42 MB.

## The lines

Every command writes a `start` line first and an `end` line last:

```json
{"type":"start","runner":"0.6.0","xcode":"27.2","ios":"27.2","bundleId":"com.example.app"}
```

If the runner crashes, there is no `end` line, and the exit code is 1.

### A walk

```json
{"type":"step","index":1,"utterance":"Home Button","possiblyTruncated":false,"moved":false,"ring":{"x":0,"y":62,"width":201,"height":48},"seconds":2.3}
{"type":"step","index":2,"utterance":null,"error":"noSpeech","moved":true,"ring":{"x":16,"y":170.67,"width":96,"height":96},"seconds":9.17}
{"type":"step","index":3,"utterance":"Gift wrap, Choose paper","possiblyTruncated":false,"moved":true,"ring":{"x":16,"y":702,"width":370,"height":99.33},"seconds":0.51}
{"type":"stay","utterance":"Gift wrap, Choose paper","possiblyTruncated":false,"moved":false,"ring":{"x":16,"y":702,"width":370,"height":99.33},"seconds":2.29}
{"type":"stay","utterance":"Gift wrap, Choose paper","possiblyTruncated":false,"moved":false,"ring":{"x":16,"y":702,"width":370,"height":99.33},"seconds":2.29}
{"type":"end","reason":"stayed","steps":3}
```

**`step`**: one for the first element, then one for every move forward after which VoiceOver was somewhere else.

| Field | Meaning |
|---|---|
| `index` | Counts the `step` lines, from 1 |
| `utterance` | What VoiceOver said, unchanged. `null` when it said nothing |
| `error` | Only without speech: `noSpeech`, Apple's name for it |
| `possiblyTruncated` | Only with speech. `true` when the text is exactly 64 UTF-16 units long: VoiceOver sometimes cuts a text there |
| `repeat` | Only with `"moved":null`, when the text is the same as in the line before: 1, 2, and so on |
| `moved` | `true`: the ring is in another place. `false`: the ring and the screen are the same. `null`: the screen does not show it, for instance after a scroll. Step 1 comes from the last move back, so there it is `false` or `null` |
| `ring` | The frame of VoiceOver's ring: the frame of its element, in points from the top left of the screen. `null` when there is no ring, when it is not clear which one is VoiceOver's, or when the Caption Panel covers its lower side |
| `seconds` | How long Apple's call took. Information only |
| `picture` | Only with `--pictures`: the file with the screenshot after this move, `001.png`, `002.png` and so on. On `stay` lines too |

**`stay`**: a move forward after which VoiceOver was still in the same place. It has no `index`. VoiceOver sometimes loses a move, so the runner waits half a second and tries again. Two `stay` lines in a row with the same words are the end. Two elements with the same frame look the same: the second one is a `stay` line in other words.

**`end`**: written after VoiceOver is off.

| Field | Meaning |
|---|---|
| `reason` | `stayed`: VoiceOver stayed twice in a row with the same words. `repeat`: the same text came `--max-repeats` times more. `silent`: `--max-silent` moves in a row without speech. `limit`: `--max-moves` was reached. `error`: the walk broke off |
| `message` | Only with `error` |
| `steps` | The number of `step` lines without `repeat` |

**The first element.** VoiceOver mostly starts on the first element, but an app can put it elsewhere. So the runner first moves back until VoiceOver stays, by the same rules. These moves are not printed.

**How the ring is found.** Apple's service gives the text only, not the element and not whether VoiceOver moved. So the runner takes a screenshot after every move and looks for VoiceOver's ring, which looks the same on every screen. There are two kinds, at 3 pixels per point:

| Kind | Around | From outside to inside | Frame of the element |
|---|---|---|---|
| 1 | Elements with a round shape of their own, and most elements of iOS | 3 pixels white, 6 black, 3 white | 3 pixels inside the outermost black pixel |
| 2 | All others | 1 white, 1 grey (`808080`), 5 black, 1 half black | 5 pixels inside the outermost black pixel on the left and at the top, 2 on the right and at the bottom |

In dark mode, black and white change places. Without `--pictures` the screenshots stay in memory and are never written to disk; with it, one at a time stays in memory until it is written. iOS's Caption Panel, the grey block at the bottom with VoiceOver's words, is found when VoiceOver comes on and left out of the search for the ring; the pictures that `--pictures` keeps show it.

### An audit

`XCUIApplication.performAccessibilityAudit`, one call for each kind, so that a kind that fails costs only itself:

```json
{"type":"issue","kind":"sufficientElementDescription","summary":"Element has no description","detail":"This RCTImageComponentView is missing useful accessibility information.","element":{"type":"other","label":"","identifier":"","frame":{"x":16,"y":170.67,"width":96,"height":96}}}
{"type":"error","kind":"textClipped","message":"…"}
{"type":"end","reason":"done","issues":1,"seconds":{"contrast":0.26,"dynamicType":1.66}}
```

- **`issue`**: Apple's `compactDescription` and `detailedDescription`, unchanged, and the element: `type` is Apple's name for `XCUIElement.ElementType`, `identifier` is `""` when there is none. A field that cannot be read is `null`; `element` is `null` when Apple gives none.
- **`error`**: a kind that could not run, with Apple's message. The other kinds still run.
- **`end`**: `reason` is `done` when every kind ran, `incomplete` when some did, `error` when none did. `seconds` is per kind.

During `dynamicType` and `textClipped` the app is shown with other text sizes for a moment. VoiceOver goes off first.

### A tree dump

One `XCUIApplication.snapshot()` of the app, written as one line with the whole tree:

```json
{"type":"tree","root":{"type":"application","identifier":"","label":"My App","value":null,"placeholder":null,"title":"","frame":{"x":0,"y":0,"width":402,"height":874},"enabled":true,"selected":false,"hasFocus":false,"children":[…]}}
{"type":"end","reason":"done","elements":59,"seconds":0.02}
```

| Field | Meaning |
|---|---|
| `type` | Apple's name for `XCUIElement.ElementType`, as in an audit |
| `identifier`, `label`, `title` | As XCUITest gives them, `""` when empty. `identifier` is the testID of React Native and the `accessibilityIdentifier` of UIKit |
| `value` | As text: XCUITest gives a value of any type. `null` when there is none |
| `placeholder` | Apple's `placeholderValue`, `null` when there is none |
| `frame` | In points from the top left of the screen. `null` when Apple gives a frame without finite numbers |
| `enabled`, `selected`, `hasFocus` | As XCUITest gives them. `hasFocus` does not follow VoiceOver: it stays `false` for every element |
| `children` | The elements inside, in XCUITest's order |

The `end` line has `elements`, the number of elements in the tree, and `seconds`, how long the snapshot took.

A dump takes 4 to 6 seconds, nearly all of it to start and end xcodebuild. The snapshot of a screen with 59 elements took 0.02 seconds.

What the tree does not have, because XCUITest does not give it: the heading of a text (a text with the header trait is a `staticText`), other traits, custom actions, and the difference between a group and a plain element (both are `other`). By Apple's header, `dictionaryRepresentation` holds the same fields as the snapshot.

### A turn

`XCUIDevice.shared.orientation`, as a person turns the phone. It needs no app, so it also turns back a simulator whose app is gone. The `start` line has no `bundleId`.

```json
{"type":"end","reason":"done","orientation":"landscape","was":"portrait"}
```

`was` is the orientation before: `portrait`, `landscape` (either side) or `other`. A simulator that was never turned says `other`. The simulator stays turned after the command, and an app that allows the orientation turns with it; an app that does not stays as it was, and so does its screenshot, byte for byte. A screenshot of a turned simulator keeps the upright size, with the app drawn turned in it. A turn takes 4 to 7 seconds, nearly all of it to start and end xcodebuild.

## The lock

`run.sh` takes an exclusive lock on this file, one per simulator, with the UDID in capitals:

```sh
"$(getconf DARWIN_USER_CACHE_DIR)/talkover-$UDID.lock"
```

It opens the file on descriptor 9 and takes the lock with `lockf -s -t 5 9`, a `flock(2)` lock. It waits up to 5 seconds, so that another tool can hold the lock for a moment. Then a second run on the same simulator is refused. xcodebuild inherits the descriptor, so the lock holds until `run.sh` and xcodebuild are both gone, also after a `kill -9` of `run.sh`, while VoiceOver is still being turned off. The file stays.

Another tool that should not work on the simulator during a run, or should keep TalkOver off it, can take the same lock:

```sh
lockf -k -t 0 "$(getconf DARWIN_USER_CACHE_DIR)/talkover-$UDID.lock" my-command
```

- Use `-k`. Without it, `lockf` removes the file afterwards, and a later run then locks a new file while another process still holds the old one.
- `-t 0` gives up at once, with exit 75, when the lock is taken. Leave it out to wait.

## How `run.sh` and the runner talk

`run.sh` starts one test method with `xcodebuild test-without-building`. It hands over environment variables, with the prefix `TEST_RUNNER_`, which xcodebuild takes off:

| Variable | Value |
|---|---|
| `TALKOVER_OUTPUT` | The file the runner appends its JSON lines to, one `write()` per line. `run.sh` copies it to stdout |
| `TALKOVER_STOP` | A file that does not exist yet. Once it does, the runner stops |
| `TALKOVER_PID` | The process ID of `run.sh`. Once that process is gone, the runner stops |
| `TALKOVER_XCODE` | The version of Xcode, for the `start` line |
| `TALKOVER_BUNDLE_ID` | The app |
| `TALKOVER_MAX_REPEATS`, `TALKOVER_MAX_SILENT`, `TALKOVER_MAX_MOVES` | For a walk |
| `TALKOVER_KINDS` | For an audit, with commas |
| `TALKOVER_PICTURES` | For a walk: the full path of the folder for the screenshots, or empty |
| `TALKOVER_ORIENTATION` | For a turn: `portrait` or `landscape`, else empty |

| Test method | Work |
|---|---|
| `TalkOverRunner/VoiceOverTests/testWalk` | The walk |
| `TalkOverRunner/VoiceOverTests/testAudit` | The audit |
| `TalkOverRunner/VoiceOverTests/testTree` | The tree dump |
| `TalkOverRunner/VoiceOverTests/testTurn` | The turn |
| `TalkOverRunner/VoiceOverTests/testTurnOff` | Only turns VoiceOver off. `run.sh` starts it when VoiceOver is still on at the end, so after a crash |

On a stop (SIGINT, SIGTERM, SIGHUP, or a reader of stdout that went away), `run.sh` creates the stop file and waits for the runner, which turns VoiceOver off and writes its `end` line. A walk can take up to 20 seconds more for that.

## Layout

```
ios/run.sh                 the command
ios/test-run.sh            the checks without a simulator
ios/tests/main.swift       the checks of the ring, the end of a walk and the lines
ios/TalkOver.xcodeproj     the UI-test bundle dev.talkover.runner
ios/TalkOverRunner/        its Swift files
```

## License

Apache License 2.0. See `LICENSE`.
