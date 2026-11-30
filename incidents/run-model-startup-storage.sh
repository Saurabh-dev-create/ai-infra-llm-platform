#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ "${1:---dry-run}" != "--dry-run" ]]; then
    echo "ERROR: Live execution not authorized"
    exit 1
fi

cat <<'PLAN'
=== INC-009: Model Startup and Storage Failure ===

Preflight:
- Verify lab cluster identity
- Verify one healthy GPU inference replica
- Verify autoscaling is disabled
- Verify authenticated inference
- Record original PVC, PV and EBS identities
- Verify missing-model-cache PVC does not exist

Scenario A:
- Validate faulty deployment admission
- Require explicit fault injection approval
- Introduce invalid model revision
- Inspect container logs and restart behavior
- Observe deployment availability alerts
- Restore healthy deployment
- Verify authenticated inference

Scenario B:
- Validate faulty storage reference
- Require explicit fault injection approval
- Introduce nonexistent PVC reference
- Inspect scheduler events
- Verify original PVC remains intact
- Observe unschedulable pod alerts
- Restore healthy deployment

Recovery:
- Verify original model revision
- Verify original PVC and PV identities
- Verify model initialization
- Verify authenticated inference
- Verify alert resolution

Cost control:
- Stop inference workload
- Scale GPU capacity to zero
- Verify actual GPU instance termination

PLAN

echo "PASS: Model startup and storage incident dry run complete"
echo "PASS: No AWS or Kubernetes commands executed"
