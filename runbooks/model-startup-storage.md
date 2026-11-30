# Model Startup and Storage Failure

## Initial investigation

kubectl get pods -n inference -o wide

kubectl get deployments -n inference

kubectl get events -n inference \
  --sort-by=.lastTimestamp

## Scenario A: Model initialization failure

kubectl describe pod <pod-name> -n inference

kubectl logs <pod-name> -n inference \
  --all-containers --tail=100

kubectl logs <pod-name> -n inference \
  --previous --tail=100

kubectl get configmap model-config \
  -n inference -o yaml

kubectl get deployment vllm-qwen3 \
  -n inference -o yaml

Investigate:
- Model ID and revision
- Effective container arguments
- Model artifact availability
- Hugging Face connectivity
- Model cache permissions
- Host memory and GPU memory
- Startup probe failures

## Scenario B: Storage dependency failure

kubectl get pvc -n inference

kubectl describe pvc llm-model-cache \
  -n inference

kubectl get pv

kubectl get storageclass inference-gp3 -o yaml

kubectl get volumeattachments

kubectl get nodes -L topology.kubernetes.io/zone

kubectl get pods -n kube-system \
  -l app=ebs-csi-controller

Investigate:
- Deployment PVC reference
- PVC existence and binding status
- PV node affinity
- EBS availability zone
- CSI controller and node plugin health
- Volume attachment and mount events

## Recovery

Restore the approved baseline deployment.

Never delete the original PVC or EBS volume
as an initial troubleshooting action.

Verify:
- Correct model revision
- Correct PVC reference
- Successful volume attachment
- Model initialization
- Startup and readiness probes
- Authenticated inference
- Alert resolution

## Prevention

- Pin model revisions
- Validate model artifacts before deployment
- Validate PVC references
- Monitor startup duration
- Maintain storage capacity headroom
- Preserve model caches during rollback
- Test deployment recovery regularly
