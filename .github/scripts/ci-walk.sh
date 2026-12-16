#!/bin/bash
# SPDX-FileCopyrightText: 2026 The TalkOver contributors
# SPDX-License-Identifier: Apache-2.0
# The walk job of .github/workflows/ci.yml: a walk of Settings with VoiceOver in a new iPhone simulator
# with iOS 27.2, which is deleted at the end. Into <folder> go the JSON lines, the pictures, the lines of
# doctor, what run.sh said and the log of xcodebuild. Given a UDID, it walks that booted simulator and
# makes or deletes none: so the same steps can be tried on a Mac. Exits with the status of the walk.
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

xcrun simctl terminate "$udid" com.apple.Preferences 2> /dev/null # a running Settings keeps its scroll
xcrun simctl launch "$udid" com.apple.Preferences > /dev/null || exit 1

"$talkover" doctor --udid "$udid" > "$out/doctor.jsonl"
"$talkover" walk --udid "$udid" --bundle-id com.apple.Preferences --max-moves 12 --pictures "$out/pictures" \
  > "$out/lines.jsonl" 2> "$out/run.log"
code=$?
cat "$out/lines.jsonl" "$out/run.log"

log=$(sed -n 's/^Output of xcodebuild: //p' "$out/run.log")
[[ -n $log ]] && cp "$log" "$out/xcodebuild.log"
exit $code
