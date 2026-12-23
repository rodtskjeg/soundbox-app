#!/bin/sh
# Takes the README screenshots: runs the integration test on an iOS simulator
# and photographs the screen at every "SHOT <name>" line.
#
#   tool/screenshots.sh <simulator id> <output folder>
set -eu
device=$1
out=$2
mkdir -p "$out"
xcrun simctl status_bar "$device" override --time 9:41 --batteryState charged \
  --batteryLevel 100 --cellularBars 4 --wifiBars 3
flutter test integration_test -d "$device" --dart-define=SHOTS=true 2>&1 |
  tee "$out/log.txt" |
  while IFS= read -r line; do
    case $line in
    *"SHOT "*)
      sleep 1
      xcrun simctl io "$device" screenshot "$out/${line##*SHOT }.png" >/dev/null 2>&1
      ;;
    esac
  done
xcrun simctl status_bar "$device" clear
grep -E "All tests passed|Some tests failed" "$out/log.txt"
