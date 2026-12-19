#!/usr/bin/env bash
# Runs the design-system and localisation checks, then every module's tests on
# a simulator.
#
# Usage: scripts/test-all.sh
# SIMULATOR_ID picks the simulator (default: scripts/pick-simulator.sh).
set -uo pipefail
cd "$(dirname "$0")/.."

SIMULATOR_ID=${SIMULATOR_ID:-$(scripts/pick-simulator.sh)}
rm -rf results
mkdir -p results

pretty() {
  if command -v xcbeautify >/dev/null; then xcbeautify; else cat; fi
}

FAILED=0
echo "==> Checks"
scripts/check-design-system.sh || FAILED=1
scripts/check_localisation.py || FAILED=1

echo "==> Module tests"
(cd Modules && xcodebuild test \
  -scheme Modules-Package \
  -destination "id=$SIMULATOR_ID" \
  -resultBundlePath ../results/Modules.xcresult \
  | pretty) || FAILED=1

echo "==> App builds"
xcodegen generate >/dev/null || FAILED=1
xcodebuild build -project DogRun.xcodeproj -scheme DogRun \
  -destination "id=$SIMULATOR_ID" CODE_SIGNING_ALLOWED=NO | pretty || FAILED=1

if [ "$FAILED" -eq 0 ]; then echo "==> All passed"; else echo "==> FAILED"; exit 1; fi
