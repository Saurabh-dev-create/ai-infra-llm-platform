#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ "${1:---dry-run}" != "--dry-run" ]]; then
    echo "ERROR: Live execution not authorized"
    exit 1
fi

cat <<'PLAN'
=== INC-010: Gateway Routing Failure ===

Preflight:
- Verify lab cluster identity
- Verify KServe predictor readiness
- Verify authenticated direct inference
- Discover actual predictor Service and port
- Verify Gateway Accepted and Programmed conditions
- Verify diagnostic route and hostnames do not conflict
- Verify missing backend Service does not exist
- Render diagnostic templates with actual Service details
- Validate manifests using server-side dry run

Baseline:
- Apply isolated healthy diagnostic HTTPRoute
- Verify Accepted and ResolvedRefs conditions
- Verify authenticated gateway inference

Scenario A:
- Require explicit fault injection approval
- Apply hostname failure
- Compare direct and gateway inference
- Inspect route hostname and access logs
- Restore healthy diagnostic route
- Verify inference recovery

Scenario B:
- Require explicit fault injection approval
- Apply invalid backend reference
- Inspect ResolvedRefs condition
- Compare direct and gateway inference
- Restore healthy diagnostic route
- Verify inference recovery

Recovery:
- Verify original KServe-managed route unaffected
- Record actual failure and recovery evidence
- Delete only isolated diagnostic HTTPRoute

Cost control:
- Stop inference workload
- Scale GPU capacity to zero
- Verify actual GPU instance termination

PLAN

echo "PASS: Gateway routing incident dry run complete"
echo "PASS: No AWS or Kubernetes commands executed"
