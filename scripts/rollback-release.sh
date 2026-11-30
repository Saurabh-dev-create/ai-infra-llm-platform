#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Restoring baseline release v1.0.0"

bash scripts/deploy-release.sh v1.0.0

echo "Baseline configuration submitted."
echo "Verify reconciliation and run smoke tests."
