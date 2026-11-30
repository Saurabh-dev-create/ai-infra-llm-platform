# GPU Hardware and Utilization Incident

## Triggers
- GPUHighTemperature
- GPUCriticalTemperature
- GPUXIDError
- GPURowRemapFailure
- GPUHighUtilization

## Investigation

    kubectl get nodes -l nodepool=gpu -o wide
    kubectl describe node <gpu-node>
    kubectl exec -n inference <pod> -- nvidia-smi -q

## Prometheus metrics

    DCGM_FI_DEV_GPU_TEMP_CELSIUS
    DCGM_FI_DEV_XID_ERROR
    DCGM_FI_DEV_ROW_REMAP_FAILED
    DCGM_FI_DEV_GPU_UTIL_RATIO
    DCGM_FI_DEV_BOARD_POWER_WATTS

## Diagnosis
- Check thermal conditions and GPU health.
- Distinguish historical XID values from new errors.
- High utilization alone does not indicate failure.
- Correlate hardware errors with application impact.

## Mitigation
- Reduce workload pressure if appropriate.
- Cordon an unhealthy node.
- Verify replacement capacity and disruption constraints.
- Drain and replace the node only after approval.
- Escalate suspected hardware faults to AWS Support.

## Recovery
- Replacement GPU passes validation.
- Inference smoke test succeeds.
- No recurring hardware errors.
