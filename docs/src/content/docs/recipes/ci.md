---
title: CI
description: Keep the lines of a known-good walk in the app's repo, walk again in CI, and fail the job when VoiceOver says something else.
---

`talkover diff` compares two walks and says which stops differ. In CI, that makes a job fail when VoiceOver says something else than in a walk you checked before. TalkOver does not say whether the new words are better or worse: a person looks, and keeps the new walk when it is right.

## Keep a known-good walk

Walk the screen once, on a booted simulator with iOS 27.2, with the app open on the screen, as in the [React Native](/talkover/recipes/react-native/), [SwiftUI](/talkover/recipes/swiftui/) or [UIKit](/talkover/recipes/uikit/) recipe. From a clone of TalkOver:

```sh
bin/talkover walk --udid "$UDID" --bundle-id com.example.basket --max-moves 30 > walk.jsonl
```

Read the lines, for instance with `jq -r 'select(.type == "step") | "\(.index)  \(.utterance)"' walk.jsonl`. When they are what VoiceOver should say, keep them in the app's repo, as `walks/basket.jsonl`. They hold the app's own texts and nothing else; leave out `--pictures`, whose screenshots do not belong in the repo.

## Walk and compare in the job

The job runs on a Mac with Xcode 27.2, a booted simulator with iOS 27.2, the app installed and open on the same screen, and a clone of TalkOver:

```sh
bin/talkover walk --udid "$UDID" --bundle-id com.example.basket --max-moves 30 > walk.jsonl
bin/talkover diff walks/basket.jsonl walk.jsonl
```

Each line stops the job when it exits with another code than 0, in a shell that stops at the first error, such as `bash -e`:

| Exit | `walk` | `diff` |
|---|---|---|
| `0` | The walk ran to its end, also at its limit | VoiceOver said the same at every stop. The job goes on |
| `1` | The walk could not run or broke off. stderr says why | A stop was added, removed or changed. The lines say which |
| `2` | Not used | A file cannot be read or holds no walk, for instance a walk that broke off before its first stop |

Keep `walk.jsonl` after the job, in the way your CI keeps files, so that a person can read it. When the new walk is right, copy it over `walks/basket.jsonl` in a commit, and the next job compares with it.

## Read what differs

`diff` prints one line for each stop that differs, then a `different` line with the counts. For the walk of Apple's Settings app against a copy in which one text changed:

```json
{"type":"changed","schemaVersion":1,"before":{"line":4,"type":"step","index":3,"utterance":"General Button","possiblyTruncated":false,"moved":true},"after":{"line":4,"type":"step","index":3,"utterance":"General settings Button","possiblyTruncated":false,"moved":true}}
{"type":"different","schemaVersion":1,"added":0,"removed":0,"changed":1,"unchanged":12}
```

A `changed` line has the stop `before` and `after`, an `added` line only `after`, a `removed` line only `before`. `line` is where the stop is in its file. A stop more or less shows as one `added` or `removed` line, and the stops after it stay the same, because the stops are lined up by their texts. Every field is on the [JSON output page](/talkover/json-output/#a-diff).

To list only the texts that differ:

```sh
bin/talkover diff walks/basket.jsonl walk.jsonl | jq -r 'select(.before or .after) | "\(.type): \(.before.utterance) | \(.after.utterance)"'
```

A side that is not there, or a stop where VoiceOver said nothing, prints `null`.

## Keep the rest the same

The words follow from what is on the screen, so a walk compares well only with a walk of the same screen in the same state:

- The same app data. A time, a count or a name from a server that changes between runs shows as `changed` on every run; give the app fixed data in CI.
- The same `--max-moves`. A walk that ends at its limit stops at another place with another limit.
- The same screen, scrolled to the same place, in the same language and text size.
- The same simulator model, so that the same elements fit on the screen. `moved` is `null` after a scroll, so a scroll at another stop changes it.

`diff` leaves the ring out by default. `--ring` compares it too, with a tolerance of 2 points.
