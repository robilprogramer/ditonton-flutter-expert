#!/usr/bin/env bash
# Runs the unit & widget tests of every module with coverage and prints the
# merged line coverage. Used locally and by GitHub Actions.
#
#   ./test.sh                              # unit + widget tests
#   RUN_INTEGRATION_TESTS=true ./test.sh   # also integration tests on a device
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK tidak ditemukan. Install Flutter stable terbaru terlebih dahulu."
  exit 1
fi

for module in packages/core packages/movie packages/tv_series .; do
  echo "::group::flutter test ${module}"
  (cd "$module" && flutter test --coverage)
  echo "::endgroup::"
done

for python in python3 python; do
  # Skip stubs (e.g. the Windows Store alias) that exist but cannot run.
  if "$python" -c 'import sys' >/dev/null 2>&1; then break; fi
done
"$python" tool/coverage_summary.py --min "${MIN_COVERAGE:-95}"

if [[ "${RUN_INTEGRATION_TESTS:-false}" == "true" ]]; then
  flutter test integration_test/app_navigation_test.dart
fi
