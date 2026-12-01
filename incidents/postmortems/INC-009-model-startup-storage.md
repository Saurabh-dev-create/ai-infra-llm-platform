# INC-009 — Model Startup and Storage Failure

## Metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No

## Business impact
- Unavailable inference duration: Pending
- Failed requests: Pending
- Recovery duration: Pending

## Scenario A: Model startup failure

Root cause hypothesis:
Invalid model revision.

Evidence required:
- Effective container arguments
- vLLM startup logs
- Container termination reason
- Restart count
- Deployment availability
- Alert delivery

Actual findings: Pending.

## Scenario B: Storage dependency failure

Root cause hypothesis:
Nonexistent PVC reference.

Evidence required:
- Scheduler events
- PVC and PV status
- Original volume identity
- Pod scheduling condition
- Alert delivery

Actual findings: Pending.

## Recovery timeline

| Event | Timestamp |
|---|---|
| Fault injected | Pending |
| Failure detected | Pending |
| Alert triggered | Pending |
| Troubleshooting started | Pending |
| Baseline restored | Pending |
| Model Ready | Pending |
| Authenticated inference recovered | Pending |

## Prevention
- Validate pinned model revisions
- Validate storage dependencies
- Preserve persistent model caches
- Monitor deployment availability
- Test rollback procedures

## Lessons learned
Pending live execution.

## Final V1 validation

Status: Offline validated.

- Incident runner dry run passed.
- Missing-PVC deployment passed server-side dry run.
- Original 50Gi model-cache PVC remained Bound.
- No live storage fault was injected.
- Invalid model revision failure was not live-tested.
- Prepared fault manifest targets the legacy standalone deployment.
- Current KServe runtime uses independent ephemeral model caching.
- Actual EBS failure and recovery remain unverified.

Evidence:
- incidents/evidence/inc-009/dry-run.log
- incidents/evidence/remaining-validation.log
