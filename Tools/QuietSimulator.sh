#!/bin/bash
# Stops the simulator services that cannot work on a CI runner and spend its CPU trying anyway.
#
# GitHub's macOS runners are virtual Macs with three cores, and a booted simulator runs these on them
# for as long as it is up:
#
# - apsd cannot get a push certificate there (MobileActivation answers "Client is not supported"),
#   so it drops each connection to the push servers as soon as it is made and opens the next one,
#   about twenty times a second. With the logging that causes, it keeps one of the three cores busy.
# - intelligencetasksd traps on every request it receives and is launched again ten seconds later,
#   leaving a crash report behind each time.
#
# The tests use neither. Without them the runner is idle ten minutes after the simulator boots,
# where it otherwise never is.
#
# Usage: QuietSimulator.sh <udid>. Waits for the device to finish booting first, so it can be started
# right after `simctl boot`. Nothing here fails a job: a runtime that does not have one of the
# services just reports it.

set -uo pipefail

UDID="${1:?usage: $(basename "$0") <udid>}"
SERVICES=(com.apple.apsd com.apple.intelligencetasksd)

xcrun simctl bootstatus "$UDID" > /dev/null || {
  echo "$UDID did not finish booting, leaving its services alone"
  exit 0
}

# The simulator's own launchctl names its one domain differently from platform to platform: iOS
# wants `user/foreground`, and watchOS only knows `system`.
stop() {
  local domain
  for domain in user/foreground system; do
    xcrun simctl spawn "$UDID" launchctl bootout "$domain/$1" > /dev/null 2>&1 && return 0
  done
  return 1
}

for service in "${SERVICES[@]}"; do
  if stop "$service"; then
    echo "Stopped $service on $UDID"
  else
    echo "Could not stop $service on $UDID"
  fi
done
