#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

echo "=== 1. Operational scripts ==="

for SCRIPT in \
    scripts/karpenter-gpu-start.sh \
    scripts/karpenter-gpu-status.sh \
    scripts/karpenter-gpu-shutdown.sh
do
    bash -n "$SCRIPT"
    test -x "$SCRIPT"
    test -s "$SCRIPT"
    echo "PASS: $SCRIPT"
done

echo "=== 2. Autoscaling configuration ==="

python3 <<'PY'
import yaml
from pathlib import Path

def load(path):
    return yaml.safe_load(Path(path).read_text())

root = "kubernetes/autoscaling"

policy = load(f"{root}/policies/gpu-lifecycle-policy.yaml")
nodepool = load(f"{root}/karpenter/nodepool.yaml")
nodeclass = load(f"{root}/karpenter/ec2nodeclass.yaml")

standalone = load(f"{root}/vllm-scaledobject.yaml")
kserve = load(f"{root}/kserve-scaledobject.yaml")

isvc = load(f"{root}/workloads/inferenceservice.yaml")
deployment = load(f"{root}/workloads/vllm-deployment.yaml")

profiles = load("load-testing/profiles/autoscaling-profiles.yaml")

checks = {}

checks["Manual GPU activation"] = (
    policy["session"]["manual_activation_required"] is True
)

checks["Zero GPUs between sessions"] = (
    policy["session"]["expected_gpu_nodes_between_sessions"] == 0
)

checks["Managed GPU group disabled"] = (
    policy["capacity"]["managed_gpu_nodegroup_during_karpenter_testing"] == 0
)

checks["NodePool GPU limit"] = (
    str(nodepool["spec"]["limits"]["nvidia.com/gpu"]) == "2"
)

checks["Empty node consolidation"] = (
    nodepool["spec"]["disruption"]["consolidationPolicy"] == "WhenEmpty"
)

checks["Consolidation delay"] = (
    nodepool["spec"]["disruption"]["consolidateAfter"] == "120s"
)

checks["Private GPU nodes"] = (
    nodeclass["spec"]["associatePublicIPAddress"] is False
)

checks["Encrypted GPU storage"] = (
    nodeclass["spec"]["blockDeviceMappings"][0]["ebs"]["encrypted"] is True
)

checks["Delete GPU root volume on termination"] = (
    nodeclass["spec"]["blockDeviceMappings"][0]["ebs"]["deleteOnTermination"] is True
)

checks["IMDSv2 enforced"] = (
    nodeclass["spec"]["metadataOptions"]["httpTokens"] == "required"
)

checks["Standalone replica limits"] = (
    standalone["spec"]["minReplicaCount"] == 1
    and standalone["spec"]["maxReplicaCount"] == 2
)

checks["KServe replica limits"] = (
    kserve["spec"]["minReplicaCount"] == 1
    and kserve["spec"]["maxReplicaCount"] == 2
)

checks["KServe external autoscaler"] = (
    isvc["metadata"]["annotations"]["serving.kserve.io/autoscalerClass"]
    == "external"
)

checks["Distinct HPA names"] = (
    standalone["spec"]["advanced"]["horizontalPodAutoscalerConfig"]["name"]
    != kserve["spec"]["advanced"]["horizontalPodAutoscalerConfig"]["name"]
)

checks["Standalone independent model cache"] = (
    any(
        v.get("name") == "model-cache" and "emptyDir" in v
        for v in deployment["spec"]["template"]["spec"]["volumes"]
    )
)

checks["KServe independent model cache"] = (
    any(
        v.get("name") == "model-cache" and "emptyDir" in v
        for v in isvc["spec"]["predictor"]["volumes"]
    )
)

checks["Six autoscaling scenarios"] = (
    len(profiles["scenarios"]) == 6
)

checks["Live testing not falsely claimed"] = (
    profiles["live_tested"] is False
)

for name, passed in checks.items():
    print(f"{'PASS' if passed else 'FAIL'}: {name}")

passed = sum(bool(v) for v in checks.values())

print(f"\nConfiguration checks: {passed}/{len(checks)}")

if not all(checks.values()):
    raise SystemExit(1)

PY

echo "=== 3. Load-testing scripts ==="

python3 -m py_compile \
    load-testing/concurrent-load.py \
    load-testing/run-autoscaling-test.py

python3 load-testing/run-autoscaling-test.py \
    --scenario all > /tmp/autoscaling-dry-run.log

grep '^PASS: ' /tmp/autoscaling-dry-run.log

echo "=== 4. Terraform configuration ==="

terraform -chdir=terraform/environments/lab validate -no-color

echo
echo "PASS: Consolidated autoscaling offline validation"
echo "Live Kubernetes and GPU validation still pending"
