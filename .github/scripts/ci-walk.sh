#!/bin/bash
# SPDX-FileCopyrightText: 2026 The TalkOver contributors
# SPDX-License-Identifier: Apache-2.0
# The walk job of .github/workflows/ci.yml: a walk of Settings with VoiceOver in a new iPhone simulator
# with iOS 27.2, which is deleted at the end. Into <folder> go the JSON lines, the pictures, the lines of
# doctor, what run.sh said, the log of xcodebuild, the Mac's audio devices and the simulator's log of
# VoiceOver, speech and accessibility. A walk that ends in an error is tried once more after a minute,
# into files ending in -2. Given a UDID, it walks that booted simulator and makes or deletes none: so the
# same steps can be tried on a Mac. Exits with the status of the last walk.
# Usage: .github/scripts/ci-walk.sh <folder> [udid]
set -u

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <folder> [udid]" >&2
  exit 2
fi
out=$1
udid=${2:-}
talkover="$(cd "$(dirname "$0")/../.." && pwd)/bin/talkover"
mkdir -p "$out" || exit 1

if [[ -z $udid ]]; then
  udid=$(xcrun simctl create talkover-ci com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro \
    com.apple.CoreSimulator.SimRuntime.iOS-27-2) || exit 1
  trap 'xcrun simctl shutdown "$udid" 2> /dev/null; xcrun simctl delete "$udid"' EXIT
  echo "Made simulator $udid, booting it." >&2
  xcrun simctl bootstatus "$udid" -b > /dev/null || exit 1
fi

launch() {
  xcrun simctl terminate "$udid" com.apple.Preferences 2> /dev/null # a running Settings keeps its scroll
  xcrun simctl launch "$udid" com.apple.Preferences > /dev/null
}

# $1 ends the names of this walk's files.
walk() {
  "$talkover" walk --udid "$udid" --bundle-id com.apple.Preferences --max-moves 12 --pictures "$out/pictures$1" \
    > "$out/lines$1.jsonl" 2> "$out/run$1.log"
  code=$?
  cat "$out/lines$1.jsonl" "$out/run$1.log"
  log=$(sed -n 's/^Output of xcodebuild: //p' "$out/run$1.log")
  [[ -n $log ]] && cp "$log" "$out/xcodebuild$1.log"
}

launch || exit 1
"$talkover" doctor --udid "$udid" > "$out/doctor.jsonl"
system_profiler SPAudioDataType > "$out/audio.txt" 2>&1
walk ""
# VoiceOver may still be getting ready on a new machine.
if grep -q '"reason":"error"' "$out/lines.jsonl"; then
  echo "The walk ended in an error: one more walk in 60 seconds." >&2
  sleep 60
  launch || exit 1
  walk -2
fi

xcrun simctl spawn "$udid" log show --last 30m --style compact --predicate \
  'process CONTAINS[c] "VoiceOver" OR process == "testmanagerd" OR subsystem CONTAINS[c] "accessibility" OR subsystem CONTAINS[c] "speech" OR subsystem CONTAINS[c] "tts"' \
  > "$out/simulator.log" 2>&1
exit $code
