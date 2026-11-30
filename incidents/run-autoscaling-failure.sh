#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ "${1:---dry-run}" != "--dry-run" ]]; then
    echo "ERROR: Live execution not authorized"
    exit 1
fi

cat <<'PLAN'
=== INC-008: Autoscaling Failure ===

Preflight:
- Verify lab cluster identity
- Verify healthy standalone autoscaling workload
- Verify managed GPU capacity is zero
- Verify exactly one Karpenter GPU node
- Verify independent model caches
- Verify monitoring and authenticated inference

Scenario A: KEDA metric failure
- Verify healthy scaling signal
- Validate faulty ScaledObject admission
- Require explicit fault injection approval
- Introduce invalid PromQL
- Observe KEDA errors and fallback behavior
- Inspect HPA conditions
- Restore healthy ScaledObject
- Verify metric recovery

Scenario B: Karpenter capacity constraint
- Establish one healthy GPU replica
- Apply restricted NodePool after approval
- Verify effective NodePool limits
- Generate controlled scaling demand
- Verify second replica is requested
- Inspect Pending pod and Karpenter logs
- Restore healthy NodePool limits
- Verify additional GPU provisioning
- Verify inference readiness

Recovery:
- Verify successful authenticated inference
- Verify queue drainage and alert resolution
- Record actual recovery duration

Cost control:
- Stop load generation
- Disable workload autoscaling
- Stop inference workloads
- Remove lab GPU NodePool
- Verify all lab GPU instances terminated

PLAN

echo "PASS: Autoscaling failure incident dry run complete"
echo "PASS: No AWS or Kubernetes commands executed"
