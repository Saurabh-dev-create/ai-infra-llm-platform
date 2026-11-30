# Production-Style Incident Management

## Detection
- Receive PagerDuty alert.
- Acknowledge and record incident start time.
- Assess user impact and affected components.

## Investigation
- Establish incident scope and severity.
- Inspect metrics, logs, events and recent changes.
- Record hypotheses and supporting evidence.
- Preserve diagnostic evidence before disruptive actions.

## Mitigation
- Prioritize service restoration.
- Choose reversible, low-risk actions.
- Obtain approval before destructive or costly changes.
- Verify AWS quota, capacity and budget before scaling.

## Recovery
- Run smoke tests and representative workload tests.
- Confirm metrics and alerts recover.
- Resolve PagerDuty incident after verification.

## Postmortem
- Incident summary and business impact.
- Detection and recovery timeline.
- Root cause and contributing factors.
- Mitigation and permanent corrective actions.
- Action owners and follow-up deadlines.

## Lab safety
- Never leave GPU nodes running between sessions.
- Do not modify unrelated Zevinq infrastructure.
- Clearly distinguish simulated incidents from actual outages.
- Never include credentials in incident evidence.
