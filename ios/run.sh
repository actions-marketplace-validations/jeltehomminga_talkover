#!/bin/zsh -f
# SPDX-FileCopyrightText: 2026 The TalkOver contributors
# SPDX-License-Identifier: Apache-2.0
# Walks the screen that is showing in a booted iOS Simulator with VoiceOver, runs Apple's accessibility
# audit on it, or dumps its accessibility tree, and prints JSON lines; everything from xcodebuild goes to a
# log file. README.md describes the lines, and how this script and the runner talk. The runner is built
# first when its source has changed.
#
# zsh, not bash: a command that a script starts with & ignores SIGINT from its first moment. bash cannot
# trap a signal that was ignored at the start, zsh can.
zmodload zsh/system
trap - INT TERM HUP # during the checks and the build a signal simply ends this script
trap '' PIPE        # a reader of stdout that went away is handled in copy
setopt no_bg_nice   # zsh gives commands started with & a lower priority

version=27.2 # of Xcode and iOS. On 27.0 VoiceOver breaks after it was turned off and on.
kinds=(contrast elementDetection hitRegion sufficientElementDescription dynamicType textClipped trait)
usage="Usage: $0 walk --udid <udid> --bundle-id <id> [--max-repeats n] [--max-silent n] [--max-moves n] [--pictures folder]
       $0 audit --udid <udid> --bundle-id <id> [--kinds contrast,hitRegion]
       $0 tree --udid <udid> --bundle-id <id>
       $0 turn --udid <udid> --orientation portrait|landscape
The kinds, all by default: ${(j:, :)kinds}."

# In a subshell: zsh ends a script when a write to a closed stderr fails, and we still have to turn VoiceOver off.
say() (print -r -- "$1" >&2)

fail() {
  say "$1"
  exit 1
}

command=$1
case $command in
  walk)
    method=testWalk
    allowed=(--udid --bundle-id --max-repeats --max-silent --max-moves --pictures)
    required=(--udid --bundle-id)
    stopping="Turning VoiceOver off can take up to 20 seconds."
    ;;
  audit)
    method=testAudit
    allowed=(--udid --bundle-id --kinds)
    required=(--udid --bundle-id)
    stopping="The audit ends when the kind that is running is done."
    ;;
  tree)
    method=testTree
    allowed=(--udid --bundle-id)
    required=(--udid --bundle-id)
    stopping="The tree dump ends when its snapshot is done."
    ;;
  turn)
    method=testTurn
    allowed=(--udid --orientation)
    required=(--udid --orientation)
    stopping="The turn ends in a moment."
    ;;
  *) fail "$usage" ;;
esac
shift
typeset -A option=(--max-repeats 2 --max-silent 3 --max-moves 200 --kinds ${(j:,:)kinds} --pictures '')
while (($#)); do
  (($allowed[(Ie)$1])) || fail "Unknown option: $1"$'\n'"$usage"
  [[ -n $2 && $2 != --* ]] || fail "$1 needs a value."
  option[$1]=$2
  shift 2
done
for name in $required; do
  [[ -n $option[$name] ]] || fail "$usage"
done
[[ -z $option[--orientation] || $option[--orientation] == (portrait|landscape) ]] ||
  fail "--orientation has to be portrait or landscape, not $option[--orientation]."
for name in --max-repeats --max-silent --max-moves; do
  [[ $option[$name] =~ '^[1-9][0-9]{0,8}$' ]] || fail "$name has to be a whole number from 1, not $option[$name]."
done
typeset -U asked=("${(@s:,:)option[--kinds]}") # quotes and @ keep an empty name, so that it is refused
for name in "$asked[@]"; do
  (($kinds[(Ie)$name])) || fail "Unknown kind: \"$name\""$'\n'"$usage"
done
udid=${(U)option[--udid]}
[[ $udid =~ '^[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}$' ]] ||
  fail "$option[--udid] is not the UDID of a simulator. xcrun simctl list devices shows them."
pictures=${option[--pictures]:+${option[--pictures]:a}} # before the cd: relative to the folder of the caller

# One run per simulator, also from another checkout. xcodebuild inherits descriptor 9, so the lock holds
# until this script and xcodebuild are both gone, also after a kill -9 of this script. Before the checks,
# which take a second: a caller that turns the simulator back waits for this lock, so it must come first.
exec 9> "$(getconf DARWIN_USER_CACHE_DIR)/talkover-$udid.lock" || exit 1
# Up to 5 seconds: another tool may hold the lock for a moment.
lockf -s -t 5 9 || fail "A run is already up on this simulator, or is still turning VoiceOver off."

cd "${0:A:h}" || exit 1

found=$(xcodebuild -version 2>&1)
[[ ${found%%$'\n'*} == "Xcode $version" ]] ||
  fail "The runner needs Xcode $version. xcodebuild -version says: $found"
found=$(xcrun simctl getenv "$udid" SIMULATOR_RUNTIME_VERSION 2>&1) ||
  fail "Simulator $udid is not booted or does not exist. simctl says: $found"
[[ $found == "$version" ]] || fail "The runner needs a simulator with iOS $version. $udid has iOS $found."

[[ -z $pictures ]] || mkdir -p -- "$pictures" || fail "The folder for the pictures cannot be made: $pictures"

run=$(mktemp -d) || exit 1
log=$run/xcodebuild.log
say "Output of xcodebuild: $log"

mkdir -p build
exec 8> build/.lock || exit 1
lockf -s 8
product=(build/Build/Products/*.xctestrun(N))
# Only the sources: the first build of a checkout adds folders to TalkOver.xcodeproj, and Xcode keeps user data there.
if [[ $#product -ne 1 || ! -e build/.built ||
  -n $(find TalkOver.xcodeproj/{project.pbxproj,xcshareddata} TalkOverRunner -newer build/.built -print) ]]; then
  say "Building the runner first."
  rm -f build/.built $product
  : > build/.started # becomes the stamp: an edit during the build has to count as newer
  # xcodebuild gets no locks: a build can leave services behind that would hold them. The subshell keeps
  # the lock for the build until xcodebuild is done, also when this script is killed.
  if ! (
    xcodebuild build-for-testing -project TalkOver.xcodeproj -scheme TalkOverRunner \
      -destination 'generic/platform=iOS Simulator' -derivedDataPath build < /dev/null >> "$log" 2>&1 8>&-
    exit $?
  ) 9>&-; then
    fail "The build failed. The whole output is in $log"$'\n'"$(grep 'error:' "$log")"
  fi
  mv build/.started build/.built
fi
cp -cR build/Build/Products "$run/" # a copy, because another run may build again during this run
exec 8>&-
product=("$run"/Products/*.xctestrun(N))

# Starts one test method. xcodebuild gets a session of its own and is not our child: a caller may kill
# our process group or all our descendants, and killing xcodebuild leaves VoiceOver on.
start() {
  pid=$(
    TEST_RUNNER_TALKOVER_OUTPUT=$run/out.jsonl \
    TEST_RUNNER_TALKOVER_STOP=$run/stop \
    TEST_RUNNER_TALKOVER_PID=$$ \
    TEST_RUNNER_TALKOVER_XCODE=$version \
    TEST_RUNNER_TALKOVER_BUNDLE_ID=$option[--bundle-id] \
    TEST_RUNNER_TALKOVER_MAX_REPEATS=$option[--max-repeats] \
    TEST_RUNNER_TALKOVER_MAX_SILENT=$option[--max-silent] \
    TEST_RUNNER_TALKOVER_MAX_MOVES=$option[--max-moves] \
    TEST_RUNNER_TALKOVER_PICTURES=$pictures \
    TEST_RUNNER_TALKOVER_ORIENTATION=$option[--orientation] \
    TEST_RUNNER_TALKOVER_KINDS=${(j:,:)asked} \
      /usr/bin/perl -MPOSIX=setsid -e 'setsid; exec @ARGV or die' \
      xcodebuild test-without-building -xctestrun "$product" -destination "platform=iOS Simulator,id=$udid" \
      "-only-testing:TalkOverRunner/VoiceOverTests/$1" -parallel-testing-enabled NO \
      -collect-test-diagnostics never -resultBundlePath "$run/$1.xcresult" \
      < /dev/null >> "$log" 2>&1 &
    print $!
  )
}

stop() {
  [[ -e $run/stop ]] && return
  : > "$run/stop"
  SECONDS=0
  say "Stopping. $stopping"
}

# Prints what the runner wrote since the last time.
copy() {
  local result=0
  while ((result == 0)); do
    sysread -i 3 -o 1
    result=$?
  done
  ((result == 3)) && stop # nobody reads our stdout any more
}

voiceover_on() {
  [[ $(xcrun simctl spawn "$udid" defaults read com.apple.Accessibility VoiceOverTouchEnabled 2> /dev/null) == 1 ]]
}

: > "$run/out.jsonl"
exec 3< "$run/out.jsonl"
trap stop INT TERM HUP
start $method
while kill -0 $pid 2> /dev/null; do
  copy
  [[ $sysparams[ppid] == $PPID ]] || stop # our caller is gone; PPID keeps its first value
  [[ -e $run/stop ]] && ((SECONDS > 60)) && kill -9 $pid # it hangs; testTurnOff has to do it
  sleep 0.1
done
copy
trap '' INT TERM HUP # a signal would break off the commands that check that VoiceOver is off

code=0
if voiceover_on; then
  say "The runner left VoiceOver on. Turning it off."
  start testTurnOff
  SECONDS=0
  while kill -0 $pid 2> /dev/null; do
    ((SECONDS > 60)) && kill -9 $pid
    sleep 0.1
  done
  if voiceover_on; then
    say "VoiceOver is still on in simulator $udid. The log may say why: $log"
    code=1
  fi
fi

end=$(tail -n 1 "$run/out.jsonl" | jq -c 'select(.type == "end")' 2> /dev/null)
if [[ -z $end ]]; then
  say "The runner ended early, without an end line. The log may say why: $log"
  code=1
elif [[ $(jq -r .reason <<< "$end") == error ]]; then
  say "The $command ended with an error: $(jq -r .message <<< "$end")"
  code=1
elif [[ $(jq -r .reason <<< "$end") == incomplete ]]; then
  say "The $command is incomplete. Each error line names a kind that failed and says why."
fi
rm -rf "$run/out.jsonl" "$run/stop" "$run/Products" "$run/$method.xcresult" "$run/testTurnOff.xcresult"
exit $code
