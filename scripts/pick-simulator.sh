#!/usr/bin/env bash
# Prints the UDID of an available iPhone simulator on the newest installed iOS
# runtime. Used by CI so the workflow doesn't hard-code a device name that
# changes with every Xcode release.
#
# Prefers an ordinary "iPhone N Pro". Sorting every iPhone by name would pick
# the iPhone Duo, which moves bar buttons to the side of the screen, where the
# UI tests don't look for them. Set SIMULATOR_ID to test on a particular one.
set -euo pipefail

# (The newest iOS can be listed as more than one runtime, so runtimes are
# compared by version number and all of the newest one's phones considered.)
xcrun simctl list devices available --json | jq -r '
  [ .devices
    | to_entries[]
    | select(.key | test("SimRuntime\\.iOS-"))
    | (.key | capture("iOS-(?<major>[0-9]+)-(?<minor>[0-9]+)") | [(.major | tonumber), (.minor | tonumber)]) as $version
    | .value[]
    | select(.name | startswith("iPhone"))
    | {version: $version, name, udid}
  ]
  | (map(.version) | max) as $newest
  | map(select(.version == $newest))
  | (map(select(.name | test("^iPhone [0-9]+ Pro$"))) as $pro
     | if ($pro | length) > 0 then $pro else . end)
  | sort_by(.name)
  | last.udid
'
