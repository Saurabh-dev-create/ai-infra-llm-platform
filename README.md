# Production-Style GPU-Backed LLM Inference Platform

### AI Infrastructure | GPU Orchestration | LLM Serving | Reliability Engineering

![AWS](https://img.shields.io/badge/AWS-EKS-FF9900)
![Kubernetes](https://img.shields.io/badge/Kubernetes-Orchestration-326CE5)
![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA)
![NVIDIA](https://img.shields.io/badge/NVIDIA-A10G%20%7C%20L4-76B900)
![vLLM](https://img.shields.io/badge/vLLM-Inference-blue)
![KServe](https://img.shields.io/badge/KServe-Model%20Serving-blue)
![Prometheus](https://img.shields.io/badge/Prometheus-Monitoring-E6522C)
![Grafana](https://img.shields.io/badge/Grafana-Observability-F46800)
![KEDA](https://img.shields.io/badge/KEDA-Autoscaling-blue)
![Karpenter](https://img.shields.io/badge/Karpenter-Node%20Provisioning-blue)
![Status](https://img.shields.io/badge/V1-Technically%20Validated-success)

An end-to-end, production-style AI infrastructure platform
designed to deploy, operate, benchmark, scale and troubleshoot
self-hosted large language models on GPU-backed Kubernetes
infrastructure.

The platform combines infrastructure automation, GPU scheduling,
high-performance inference, Kubernetes-native model serving,
observability, SLO engineering, dynamic capacity provisioning
and controlled failure experiments.

> This is an independent, hands-on engineering lab deployed
> on actual AWS infrastructure. It is not a customer production
> environment. Measured results, controlled experiments,
> synthetic tests and projected cost savings are distinguished
> throughout the documentation.

---

## 1. Engineering Highlights

| Engineering achievement | Validated result |
|---|---|
| Single-GPU inference throughput improvement | **81.42%** |
| Time to first token (TTFT) p95 reduction | **91.21%** |
| Optimized inference throughput | **192.688 output tokens/sec** |
| Estimated output token cost reduction | **44.64%** |
| Dynamic GPU autoscaling throughput improvement | **35.75%** |
| Autoscaling workload requests | **1,362 successful / 1,362 total** |
| Autoscaling workload failures | **0** |
| Automatic GPU capacity lifecycle | **1 → 2 → 1** |
| Grafana dashboards | **4 dashboards / 50 panels** |
| Prometheus custom alerting rules | **32** |
| SLO recording rules | **51** |
| Healthy custom Prometheus rules | **83/83** |
| Monitoring regression suites | **10/10 passed** |
| Release gate test scenarios | **11/11 passed** |
| Incident scenarios reviewed | **10** |
| Dedicated live fault experiments | **5** |
| Terraform resources destroyed after validation | **64** |

Performance improvements were measured against specific
benchmark workloads. They should not be interpreted as
universal performance guarantees.

---

## 2. Problem Statement

Operating self-hosted LLMs introduces infrastructure and
reliability challenges beyond conventional stateless
application deployments.

These include:

- Expensive GPU infrastructure and idle capacity.
- GPU memory exhaustion during model initialization.
- Inference queue saturation under concurrent demand.
- Context-length-dependent latency degradation.
- GPU resource scheduling constraints.
- Slow container and model initialization.
- Model configuration and release regressions.
- GPU node failures and workload recovery.
- Autoscaling metric failures.
- API gateway routing and authentication failures.
- Limited visibility into inference-specific performance.

This project investigates these problems through actual
cloud deployments, measurable workloads, monitoring,
controlled fault injection and recovery validation.

---

## 3. System Architecture

```mermaid
flowchart TD
    Client["Authenticated API Client"]
    Gateway["Envoy Gateway / Gateway API"]
    Route["Kubernetes HTTPRoute"]
    Service["KServe InferenceService"]
    Predictor["vLLM Predictor Replicas"]
    Model["Qwen3-8B / BF16"]
    GPU["NVIDIA GPU Workers"]
    Cache["Per-replica Model Cache"]

    Client --> Gateway
    Gateway --> Route
    Route --> Service
    Service --> Predictor
    Predictor --> Model
    Predictor --> GPU
    Cache --> Predictor

    Predictor --> Prometheus["Prometheus"]
    GPU --> DCGM["DCGM Exporter"]
    DCGM --> Prometheus
    Prometheus --> Grafana["Grafana"]
    Prometheus --> Alertmanager["Alertmanager"]
    Alertmanager --> PagerDuty["PagerDuty"]

    Prometheus --> KEDA["KEDA"]
    KEDA --> HPA["Horizontal Pod Autoscaler"]
    HPA --> Predictor
    Predictor -. Unschedulable GPU workload .-> Karpenter["Karpenter"]
    Karpenter --> EC2["Dynamic GPU EC2 Capacity"]
    EC2 --> GPU

    Terraform["Terraform"] --> EKS["Amazon EKS"]
    EKS --> Gateway
    EKS --> GPU
    EKS --> Predictor
```

The diagram represents the logical V1 architecture.

The inference data path, observability path and autoscaling
control loop are separated to support independent
troubleshooting and lifecycle management.

### Infrastructure topology

- AWS region: `ap-south-1`
- Amazon EKS Kubernetes cluster
- Dedicated VPC
- CPU worker nodes for supporting workloads
- GPU worker nodes for model inference
- Baseline managed GPU capacity
- Dynamic GPU capacity provisioned through Karpenter
- Internal Envoy Gateway exposure
- Terraform-managed infrastructure

The management environment uses AWS Systems Manager
Session Manager for administrative access.

---

## 4. Technology Stack

| Layer | Technology |
|---|---|
| Cloud infrastructure | AWS |
| Infrastructure as Code | Terraform |
| Container orchestration | Amazon EKS / Kubernetes |
| GPU compute | EC2 g5.xlarge / g6.xlarge |
| GPU hardware | NVIDIA A10G / NVIDIA L4 |
| GPU resource discovery | NVIDIA Device Plugin |
| Model serving | KServe Standard mode |
| Inference engine | vLLM |
| Language model | Qwen3-8B |
| Model precision | BF16 |
| API gateway | Envoy Gateway |
| Traffic routing | Kubernetes Gateway API |
| Storage | Amazon EBS gp3 / EmptyDir |
| Metrics | Prometheus |
| GPU telemetry | NVIDIA DCGM Exporter |
| Visualization | Grafana |
| Alert routing | Alertmanager |
| Incident notification | PagerDuty |
| Workload autoscaling | KEDA / HPA |
| GPU node provisioning | Karpenter |
| Performance testing | Python load-testing utilities |
| Operational automation | Bash / Python |
| Version control | Git |

---

## 5. Infrastructure as Code

AWS infrastructure is organized into reusable Terraform
modules to separate networking, identity, Kubernetes,
worker capacity and autoscaling infrastructure.

### Terraform module structure

```text
terraform/
├── bootstrap/
├── environments/
│   └── lab/
└── modules/
    ├── addons/
    ├── eks/
    ├── iam/
    ├── karpenter/
    ├── node-groups/
    └── vpc/
```

Infrastructure engineering objectives:

- Repeatable environment provisioning.
- Separation of CPU and GPU capacity.
- Dedicated networking and IAM configuration.
- Controlled GPU activation.
- Dynamic GPU provisioning.
- Infrastructure lifecycle verification.
- Complete teardown of temporary lab resources.

The V1 deployment and subsequent destruction were
performed against actual AWS infrastructure.

---

## 6. GPU Infrastructure and Scheduling

The primary inference environment uses NVIDIA A10G GPUs
with approximately 24 GB of GPU memory.

NVIDIA L4 compatibility was also demonstrated during
the managed GPU node replacement experiment.

### GPU scheduling principles

- One GPU allocated per inference replica.
- Explicit GPU resource requests.
- Separation of CPU and GPU workloads.
- GPU device discovery and allocatable resource validation.
- Node placement constraints.
- Instance-type-aware capacity provisioning.
- Monitoring of GPU memory and utilization.

A controlled scheduling experiment demonstrated that
a pod requesting two GPUs cannot be scheduled on
separate single-GPU Kubernetes nodes.

Karpenter correctly identified that the permitted
instance type could not satisfy the pod's resource
requirements.

See [GPU scheduling architecture](docs/architecture/gpu-scheduling.md).

---

## 7. LLM Serving and Model Configuration

The inference platform uses vLLM to serve Qwen3-8B
through KServe in Standard deployment mode.

### Baseline inference configuration

| Parameter | Value |
|---|---|
| Model | Qwen/Qwen3-8B |
| Precision | BF16 |
| Maximum model length | 4096 |
| Maximum concurrent sequences | 4 |
| Maximum batched tokens | 4096 |
| GPU memory utilization | 0.90 |
| Tensor parallel size | 1 |
| Chunked prefill | Enabled |
| GPUs per replica | 1 |

The baseline configuration was retained following
experimental performance tuning.

![vLLM Engine Initialization](docs/screenshots/vllm-engine-initialization.png)

*Figure 1: vLLM initialization for Qwen3-8B using BF16 precision, a 4096-token context limit, chunked prefill and configurable GPU memory allocation.*

### Model cache evolution

The initial serving configuration used a 50 GiB
encrypted EBS-backed persistent model cache.

During horizontal scaling validation, the active
predictor was migrated to independent per-replica
EmptyDir model caches.

This removed the shared ReadWriteOnce volume
dependency between replicas.

The trade-off is increased model initialization
time when a new replica or GPU node starts.

The original persistent volume was preserved during
the migration and removed during final lab teardown.

---

## 8. API Gateway and Authentication

Envoy Gateway and Kubernetes Gateway API provide
the inference routing layer.

The validated request path is:

```text
API Client
    |
    v
Envoy Gateway
    |
    v
HTTPRoute
    |
    v
KServe Predictor Service
    |
    v
vLLM Inference Engine
    |
    v
NVIDIA GPU
```

### Authentication validation

| Request | Observed result |
|---|---|
| Authenticated inference | HTTP 200 |
| Unauthenticated inference | HTTP 401 |
| Invalid diagnostic backend reference | HTTP 500 |
| Restored diagnostic backend reference | HTTP 200 |

The gateway routing incident was isolated from the
canonical inference route.

The canonical route remained functional during the
diagnostic route failure experiment.

This validates routing isolation in the tested
scenario, not comprehensive API security.

---

## 9. Observability and SLO Engineering

The monitoring stack provides visibility into
infrastructure, GPU hardware, inference engine
behavior and service reliability.

```mermaid
flowchart LR
    A["vLLM Metrics"] --> P["Prometheus"]
    B["DCGM GPU Metrics"] --> P
    C["Kubernetes Metrics"] --> P
    P --> R["Recording Rules"]
    P --> G["Grafana Dashboards"]
    P --> AR["Alerting Rules"]
    R --> G
    AR --> AM["Alertmanager"]
    AM --> PD["PagerDuty"]
    PD --> E["Incident Investigation"]
```

### Custom Grafana Dashboards

![Custom AI Infrastructure Grafana Dashboards](docs/screenshots/grafana-dashboards.png)

*Figure 2: Four custom Grafana dashboards provisioned for GPU
monitoring, inference performance, engine saturation, and
SLO/error-budget tracking.*

### GPU Hardware Monitoring

![DCGM Prometheus Telemetry](docs/screenshots/dcgm-prometheus-telemetry.png)

*Figure 3: Prometheus query validation of NVIDIA A10G GPU memory capacity, memory consumption and temperature. The XID error query returned no matching time series.*

![GPU Hardware Monitoring](docs/screenshots/gpu-overview.png)

*Figure 4: DCGM-backed GPU monitoring showing GPU utilization, VRAM consumption and available GPU memory during model-serving operation.*

### LLM Inference Performance

![LLM Inference Performance](docs/screenshots/inference-latency.png)

*Figure 5: Live inference telemetry tracking TTFT, TPOT, inter-token latency and end-to-end request latency.*

### vLLM Engine Saturation

![vLLM Engine Saturation](docs/screenshots/vllm-engine-metrics.png)

*Figure 6: Monitoring running requests, waiting requests, scheduling pressure and KV cache utilization.*

### SLO and Error Budget Monitoring

![SLO and Error Budget Monitoring](docs/screenshots/slo-error-budget.png)

*Figure 7: End-to-end inference latency SLO monitoring with 100% observed SLI compliance against a 95% target, error budget tracking and multi-window burn rate monitoring.*

### Monitoring coverage

| Category | Metrics and signals |
|---|---|
| GPU | Utilization, memory, temperature, power |
| Inference | Request throughput, token throughput |
| Latency | TTFT, TPOT, end-to-end latency |
| Engine | Running requests, waiting requests |
| KV cache | Occupancy and preemptions |
| Kubernetes | Pod readiness, restarts, node health |
| Autoscaling | Replica state and capacity shortfall |
| Reliability | Availability and SLO burn rates |

### Validated monitoring results

- 25/25 scrape targets healthy at validation.
- Four Grafana dashboards.
- 50 provisioned dashboard panels.
- 32 custom alerting rules.
- 51 SLO recording rules.
- 83/83 custom rules loaded and healthy.
- 10/10 monitoring regression suites passed.
- PagerDuty warning and critical routing verified.
- Synthetic critical incident recovery verified.

### Provisional performance objectives

| Objective | Target |
|---|---|
| TTFT p95 | <= 1,000 ms |
| TPOT p95 | <= 100 ms |
| End-to-end latency p95 | <= 15,000 ms |
| Successful requests | >= 99% |
| Minimum capacity-selection samples | 100 |

These objectives were used for controlled benchmarking.

Full 30-day SLO compliance was not established.

See [Monitoring validation](docs/validation/level-6-monitoring.md).

---

## 10. LLM Inference Performance Engineering

Performance benchmarking was conducted on an
actual NVIDIA A10G GPU using Qwen3-8B with BF16
precision.

### Baseline concurrency benchmark

| Concurrency | Requests | Output tokens/sec | TTFT p95 | E2E p95 |
|---:|---:|---:|---:|---:|
| 1 | 30 | 28.907 | 96.99 ms | 4.44 s |
| 2 | 50 | 54.836 | 135.09 ms | 4.70 s |
| 4 | 100 | 106.672 | 275.18 ms | 4.88 s |
| 8 | 100 | 106.211 | 5,034.75 ms | 9.65 s |
| 16 | 100 | 106.204 | 14,677.15 ms | 19.29 s |
| 32 | 128 | 106.269 | 33,929.76 ms | 38.57 s |

Concurrency 1 and 2 were exploratory tests.

Concurrency 4 was the highest baseline concurrency
meeting the provisional performance objectives
with the required sample count.

### Bottleneck investigation

Increasing client concurrency beyond four did not
produce additional meaningful throughput.

Observed evidence:

- Throughput plateaued near 106 output tokens/sec.
- Running requests remained limited to four.
- Waiting requests increased to 4, 12 and 28.
- TTFT increased significantly.
- No KV cache preemptions were observed.

The evidence supported a configured sequence-limit
bottleneck rather than demonstrated KV cache exhaustion.

#### Concurrency and Queue Saturation

![Concurrency Benchmark](docs/screenshots/concurrency-benchmark.png)

*Figure 8: Concurrency stress testing revealing a four-request execution limit, up to 28 waiting requests, increasing queue latency and inference SLO burn-rate alerts.*

### Batching optimization

The maximum concurrent sequence limit was increased
from four to eight without adding GPU infrastructure.

| Metric at concurrency 8 | Baseline | Experimental |
|---|---:|---:|
| Maximum concurrent sequences | 4 | 8 |
| Output tokens/sec | 106.211 | 192.688 |
| TTFT p95 | 5,034.75 ms | 442.70 ms |
| Peak running requests | 4 | 8 |
| Peak waiting requests | 4 | 0 |

#### vLLM Batching Optimization

![vLLM Batching Optimization](docs/screenshots/batching-optimization.png)

*Figure 9: Batching optimization using eight concurrent sequence slots, achieving peak generation throughput above 200 tokens per second while monitoring queue latency, GPU memory and KV cache utilization.*

### Measured improvement

- **81.42% higher inference throughput.**
- **91.21% lower p95 time to first token.**
- **300/300 successful experimental requests.**
- Highest tested objective-compliant concurrency
  increased from four to eight.
- No additional GPU was provisioned.

```mermaid
xychart-beta
    title "Single-GPU Throughput Optimization"
    x-axis ["Baseline", "Optimized"]
    y-axis "Output tokens/sec" 0 --> 220
    bar [106.211, 192.688]
```

The experimental configuration was rolled back
following validation.

Sustained-load and long-context testing are required
before promoting it as a permanent release.

See [Performance validation](docs/validation/level-7-performance.md).

---

## 11. KV Cache and Context-Length Analysis

Context-length experiments were performed to
investigate the relationship between prompt length,
KV cache occupancy, inference latency and throughput.

| Approx. input tokens | Peak KV cache | TTFT p95 | Output tokens/sec |
|---:|---:|---:|---:|
| 256 | 7.161% | 250.12 ms | 103.558 |
| 1024 | 15.345% | 769.81 ms | 96.833 |
| 2048 | 26.598% | 1,404.20 ms | 89.752 |
| 3584 | 42.967% | 2,342.49 ms | 81.245 |

Longer contexts increased sampled KV cache
occupancy and prefill-related latency while
reducing output throughput.

Actual KV cache exhaustion was not reproduced.

No preemptions were observed in sampled metrics.

These results motivate token-aware admission
control and workload-specific capacity planning.

---

### Context-Length Benchmark Evidence

![Context Length and KV Cache Analysis](docs/screenshots/kv-cache-benchmark.png)

*Figure 10: Increasing context length from 2,048 to 3,584 tokens increased peak KV cache utilization from 26.60% to 42.97%, alongside higher GPU utilization and prefill latency.*

## 12. Dynamic GPU Autoscaling

The platform uses Prometheus, KEDA, HPA and
Karpenter to connect inference demand with
GPU infrastructure provisioning.

```mermaid
flowchart TD
    A["Increasing inference demand"]
    B["vLLM waiting request metric"]
    C["Prometheus"]
    D["KEDA scaling decision"]
    E["HPA increases replicas"]
    F["GPU predictor pod pending"]
    G["Karpenter provisions GPU node"]
    H["NVIDIA GPU becomes allocatable"]
    I["Model initialization"]
    J["Additional predictor Ready"]
    K["Demand decreases"]
    L["HPA reduces replicas"]
    M["GPU node becomes empty"]
    N["Karpenter terminates EC2"]

    A --> B --> C --> D --> E --> F
    F --> G --> H --> I --> J
    J --> K --> L --> M --> N
```

### Scaling configuration

| Parameter | Value |
|---|---|
| Minimum inference replicas | 1 |
| Maximum inference replicas | 2 |
| Baseline managed GPU | 1 |
| Additional dynamic GPU | 1 |
| Scaling signal | Waiting inference requests |
| Queue target | 4 waiting requests per replica |
| HPA scale-down stabilization | 300 seconds |
| Karpenter consolidation | WhenEmpty |
| Consolidation delay | 120 seconds |

#### GPU Autoscaling Baseline

![GPU Autoscaling Baseline](docs/screenshots/gpu-autoscaling-baseline.png)

*Figure 11: Autoscaling baseline validation confirming NVIDIA device plugin readiness, DCGM monitoring, KEDA queue-based scaling, HPA replica limits and Karpenter GPU NodePool configuration.*

### Live autoscaling experiment

| Metric | Result |
|---|---:|
| Client concurrency | 16 |
| Measured duration | 1,209.264 seconds |
| Total requests | 1,362 |
| Successful requests | 1,362 |
| Failed requests | 0 |
| Success rate | 100% |
| Request throughput | 1.126 RPS |
| Output throughput | 144.167 tokens/sec |
| TTFT p95 | 14.674 seconds |
| TPOT p95 | 37.18 ms |
| End-to-end latency p95 | 19.282 seconds |
| HTTP 429 | 0 |
| HTTP 503 | 0 |
| HTTP 500 | 0 |
| Timeouts | 0 |

### GPU capacity lifecycle

```text
Baseline GPU:        1
Demand increases:    1
HPA requests:        2 replicas
Karpenter launches:  1 additional GPU
Total GPU capacity:  2
Demand decreases:    2
HPA scales down:     1 replica
Karpenter removes:   1 GPU
Final GPU capacity:  1
```

The additional GPU EC2 instance was confirmed
terminated after scale-down.

Compared with the single-GPU concurrency-16
baseline, measured throughput improved by
approximately **35.75%**.

The experiment included GPU provisioning and
model initialization time.

Latency objectives remained breached, demonstrating
that reactive GPU autoscaling alone does not
guarantee inference latency SLO compliance.

See [Autoscaling validation](docs/validation/level-8-autoscaling.md).

---

## 13. Model Release and Regression Protection

Model serving configuration changes are treated
as versioned releases.

| Release | Maximum context | Status |
|---|---:|---|
| v1.0.0 | 4096 | Validated baseline |
| v1.1.0 | 8192 | Experimental, unapproved |

The release gate evaluates:

- TTFT regression.
- TPOT regression.
- End-to-end latency regression.
- Throughput degradation.
- Request success rate.
- Unexpected CUDA OOM errors.
- Unexpected container restarts.
- Benchmark sample sufficiency.
- Authenticated inference.
- Actual runtime verification.
- Comparable benchmark workloads.

### Release acceptance thresholds

| Metric | Maximum allowed regression |
|---|---:|
| TTFT p95 | 20% |
| TPOT p95 | 20% |
| E2E p95 | 20% |
| Throughput reduction | 10% |
| Unexpected CUDA OOM | 0 |
| Unexpected restarts | 0 |

All 11 synthetic release gate tests passed.

Synthetic evidence was correctly rejected in live
validation mode.

The experimental context-length release was not
promoted because live candidate validation
was not completed.

Automatic promotion and CI/CD enforcement were
not demonstrated.

---

## 14. Production-Style Incident Engineering

Ten incident scenarios were prepared, investigated
or validated using a combination of live fault
experiments, measured benchmark evidence and
offline tests.

### Validation classification

| Validation method | Scenarios |
|---|---:|
| Dedicated live fault experiments | 5 |
| Live benchmark-based reviews | 2 |
| Offline and synthetic validation | 3 |
| Total | 10 |

### Incident catalog

| ID | Incident | Validation | Key result |
|---|---|---|---|
| INC-001 | CUDA OOM / precision regression | Live | BF16 rollback restored inference |
| INC-002 | Inference latency and queue saturation | Benchmark | 81.42% throughput improvement |
| INC-003 | KV cache pressure | Benchmark | Context-dependent degradation measured |
| INC-004 | GPU scheduling failure | Live | Incompatible two-GPU request diagnosed |
| INC-005 | Model release regression | Offline | 11 release gate tests passed |
| INC-006 | GPU node failure | Live | Automatic GPU replacement and inference recovery |
| INC-007 | Queue overload protection | Offline | Seven reporting tests passed |
| INC-008 | Autoscaling metric failure | Live | KEDA fallback and recovery validated |
| INC-009 | Model startup and storage failure | Offline | Dry-run validation completed |
| INC-010 | Gateway routing failure | Live | Backend reference restored |

### INC-001: CUDA OOM — Precision Regression

A controlled ServingRuntime configuration change
replaced BF16 model precision with float32.

The replacement predictor failed during GPU model
weight allocation.

Observed evidence:

- CUDA capacity: 22.30 GiB.
- Process GPU memory usage: 22.24 GiB.
- Available GPU memory: 60.69 MiB.
- Failed allocation: 384 MiB.
- Exception: torch.OutOfMemoryError.
- Four observed container restarts.
- InferenceService readiness: False.

Recovery:

- Restored the original ServingRuntime.
- Rollback to readiness: 5 minutes 23 seconds.
- Fault injection to API verification: 14 minutes 24 seconds.
- Five authenticated requests returned HTTP 200.
- Unauthorized request returned HTTP 401.
- Final container restarts: zero.

This was GPU memory exhaustion rather than
Kubernetes container RAM OOMKilled.

[Full postmortem](incidents/postmortems/INC-001-cuda-oom.md)

![CUDA Out-of-Memory Failure](docs/screenshots/inc-001-cuda-oom.png)

*Figure 12: CUDA out-of-memory failure during model initialization, where a 384 MiB allocation failed with only 60.69 MiB of GPU memory remaining.*

### INC-002: Inference Latency and Queue Saturation

Live concurrency benchmarks demonstrated
significant queue growth while throughput
remained approximately constant.

At concurrency 32:

- TTFT p95 reached 33.93 seconds.
- End-to-end p95 reached 38.57 seconds.
- Peak waiting requests reached 28.
- Running requests remained limited to four.

Increasing the sequence limit improved throughput
and reduced queueing at concurrency eight.

A separate p99 fault injection was not performed.

[Full postmortem](incidents/postmortems/INC-002-p99-latency.md)

### INC-003: KV Cache Pressure

Context-length benchmarks demonstrated increasing
KV cache occupancy and inference latency.

Sampled cache occupancy increased from
7.161% to 42.967%.

Actual cache exhaustion was not reproduced.

[Full postmortem](incidents/postmortems/INC-003-kv-cache.md)

### INC-004: GPU Scheduling Failure

An isolated diagnostic pod requested two GPUs
while permitted GPU instances provided one
GPU per node.

Kubernetes reported FailedScheduling and
Karpenter identified incompatible capacity.

Deleting the diagnostic pod removed the fault
without modifying the existing inference workload.

[Full postmortem](incidents/postmortems/INC-004-gpu-scheduling.md)

![GPU Scheduling Failure](docs/screenshots/inc-004-gpu-scheduling.png)

*Figure 13: Kubernetes scheduling failure caused by a two-GPU resource request exceeding available GPU capacity and permitted Karpenter instance types.*

### INC-005: Model Release Regression

The release acceptance gate was validated using
11 synthetic scenarios covering latency,
throughput, memory errors, restarts and
insufficient validation evidence.

The experimental release remained unapproved.

[Full postmortem](incidents/postmortems/INC-005-model-rollout.md)

### INC-006: GPU Node Failure and Recovery

A managed GPU EC2 instance was deliberately
terminated to validate infrastructure and
inference recovery.

```text
GPU EC2 termination
        |
        v
Managed node group replacement
        |
        v
Replacement Kubernetes node Ready
        |
        v
GPU resources allocatable
        |
        v
Model initialization
        |
        v
InferenceService Ready
        |
        v
Authenticated inference recovered
```

| Recovery milestone | Observed result |
|---|---|
| Original GPU | NVIDIA A10G |
| Replacement GPU | NVIDIA L4 |
| Replacement node Ready | 1m 35s |
| GPU allocatable verified | 3m 04s |
| Model readiness recovered | 12m 58s |
| End-to-end inference verified | 14m 18s |
| Authenticated requests | 5/5 HTTP 200 |
| Replacement container restarts | 0 |

The experiment demonstrated automatic managed
node replacement and workload recovery.

It did not demonstrate zero-downtime failover.

[Full postmortem](incidents/postmortems/INC-006-gpu-node-failure.md)

![Controlled GPU Node Fault Injection](docs/screenshots/inc-006-gpu-fault-injection.png)

*Figure 14: Controlled GPU instance termination following preflight safety checks, with AWS confirming acceptance of the termination request.*

![GPU Instance Replacement](docs/screenshots/inc-006-gpu-replacement.png)

*Figure 15: EC2 infrastructure lifecycle evidence showing the original g5.xlarge GPU instance terminated and a g6.xlarge GPU instance running with all three status checks passed.*

### INC-007: Queue Saturation and Overload Protection

Offline overload reporting tests and prior
live benchmark evidence were reviewed.

All seven reporting tests passed.

Envoy circuit breaker enforcement was not
live-tested.

[Full postmortem](incidents/postmortems/INC-007-queue-saturation.md)

### INC-008: Autoscaling Metric Failure

An invalid PromQL expression was introduced
into the KEDA scaling configuration.

Observed behavior:

- Prometheus returned HTTP 400.
- HPA metric became unknown.
- KEDA recorded 10 metric failures.
- Fallback became active.
- The existing predictor replica was retained.
- Restoring the valid query cleared fallback.
- Predictor remained Running with zero restarts.

Fallback under sustained high traffic was not
validated.

[Full postmortem](incidents/postmortems/INC-008-autoscaling-failure.md)

![KEDA Prometheus Scaler Failure](docs/screenshots/inc-008-keda-failure.png)

*Figure 16: KEDA scaler failure caused by a Prometheus query returning HTTP 400, disrupting queue-based autoscaling metric collection.*

### INC-009: Model Startup and Storage Failure

Model startup and storage dependency scenarios
were prepared and validated through dry runs.

No actual EBS storage failure was injected.

[Full postmortem](incidents/postmortems/INC-009-model-startup-storage.md)

### INC-010: Gateway Routing Failure

An isolated HTTPRoute was configured with a
nonexistent backend Service.

Observed behavior:

- Accepted=True.
- ResolvedRefs=False.
- BackendNotFound.
- Diagnostic route returned HTTP 500.
- Canonical route returned HTTP 200.
- Predictor remained healthy.
- Restoring the backend reference recovered HTTP 200.

Recovery and cleanup were verified 37 seconds
after fault injection.

The validation used the model-list API rather
than continuous token-generation requests.

[Full postmortem](incidents/postmortems/INC-010-gateway-routing.md)

---

![Gateway Routing Failure and Recovery](docs/screenshots/inc-010-gateway-recovery.png)

*Figure 17: Gateway routing failure returning HTTP 500 despite healthy inference backends, followed by route restoration and successful HTTP 200 validation.*

## 15. Incident Management and Operational Runbooks

The project includes operational runbooks for
infrastructure, GPU, inference, monitoring
and autoscaling incidents.

The operational workflow is:

```mermaid
flowchart LR
    A["Alert or failure signal"]
    B["Impact assessment"]
    C["Metrics and logs"]
    D["Root cause isolation"]
    E["Mitigation or rollback"]
    F["Recovery verification"]
    G["Postmortem"]
    H["Preventive actions"]

    A --> B --> C --> D --> E --> F --> G --> H
```

PagerDuty warning and critical notification
routing were validated.

A synthetic critical incident was successfully
resolved after its Prometheus condition cleared.

Real benchmark traffic also triggered latency
and SLO burn-rate alerts.

Automatic notification resolution was not
fully verified for every live incident.

See [Operational runbooks](runbooks/).

---

![PagerDuty Alert Classification](docs/screenshots/pagerduty-alert-classification.png)

*Figure 18: Triggered and resolved incidents demonstrating urgency classification and separate critical and warning notification services.*

![PagerDuty Incident Management](docs/screenshots/pagerduty-incidents.png)

*Figure 19: PagerDuty incident history demonstrating alert delivery and resolution tracking for GPU node failures, inference deployment unavailability and SLO violations during controlled incident simulations.*

## 16. GPU Capacity Planning and Cost Engineering

GPU capacity requirements were estimated using
measured request throughput, a 70% utilization
planning target and N+1 replica redundancy.

| Incoming RPS | Baseline GPUs | Optimized GPUs |
|---:|---:|---:|
| 1 | 3 | 2 |
| 5 | 10 | 6 |
| 10 | 19 | 11 |
| 25 | 44 | 25 |
| 50 | 87 | 49 |
| 100 | 173 | 96 |

### Illustrative cost model

Assumed GPU instance price: $1.50/hour.

Assumed monthly operation: 730 hours.

| Incoming RPS | Baseline monthly | Optimized monthly | Potential savings |
|---:|---:|---:|---:|
| 5 | $10,950 | $6,570 | $4,380 |
| 10 | $20,805 | $12,045 | $8,760 |
| 25 | $48,180 | $27,375 | $20,805 |
| 50 | $95,265 | $53,655 | $41,610 |
| 100 | $189,435 | $105,120 | $84,315 |

The validation report estimates a **44.64%
relative output token cost reduction**.

These are illustrative projections, not actual
AWS billing savings.

The model assumes approximately linear replica
scaling and excludes non-GPU infrastructure costs.

Actual production capacity requires sustained
workload testing and multi-replica validation.

---

## 17. Engineering Evidence and Screenshots

The project retained benchmark reports, GPU
telemetry, Kubernetes diagnostic outputs,
incident logs and infrastructure lifecycle
evidence.

The documentation evidence set covers:

- EKS and GPU infrastructure provisioning.
- GPU device discovery and allocatable resources.
- KServe and vLLM deployment.
- Authenticated inference validation.
- Grafana inference dashboards.
- GPU utilization and memory dashboards.
- Prometheus alerting and recording rules.
- PagerDuty incident notification.
- Baseline and optimized benchmarks.
- Dynamic GPU scale-up and scale-down.
- CUDA OOM diagnosis and recovery.
- GPU scheduling failure.
- GPU node replacement.
- KEDA fallback behavior.
- Gateway routing recovery.
- Terraform destruction and cleanup.

Selected sanitized screenshots will be published
under `docs/screenshots/`.

Raw operational evidence and benchmark result
files remain excluded from public Git tracking
pending sanitization.

---

## 18. Repository Structure

```text
ai-infra-llm-platform/
├── README.md
├── PROJECT_STATE.md
├── terraform/
│   ├── bootstrap/
│   ├── environments/
│   └── modules/
├── kubernetes/
│   ├── autoscaling/
│   ├── gateway/
│   ├── gpu/
│   ├── inference/
│   ├── kserve/
│   └── monitoring/
├── helm-values/
├── load-testing/
│   ├── manifests/
│   ├── profiles/
│   └── tests/
├── releases/
│   ├── policies/
│   ├── tests/
│   ├── v1.0.0/
│   └── v1.1.0/
├── incidents/
│   ├── manifests/
│   ├── postmortems/
│   └── scenarios/
├── runbooks/
├── scripts/
└── docs/
    ├── architecture/
    ├── benchmarks/
    ├── cost-analysis/
    ├── demo-videos/
    ├── incident-reports/
    ├── known-limitations/
    ├── references/
    ├── screenshots/
    └── validation/
```

Raw evidence directories are intentionally
omitted from the public repository structure.

Empty documentation directories may not appear
in Git until files are added.

---

## 19. Deployment and Reproduction

### Prerequisites

- AWS account with appropriate permissions.
- Available EC2 GPU service quotas.
- Terraform.
- AWS CLI.
- kubectl.
- Helm.
- Python.
- Git.
- Compatible Kubernetes and component versions.

### Infrastructure preparation

```bash
cd terraform/environments/lab

terraform init
terraform validate
terraform plan
```

Review environment-specific configuration,
IAM permissions, GPU quotas, resource
availability and estimated AWS costs before
applying infrastructure changes.

### Deployment sequence

1. Prepare the management environment.
2. Configure Terraform backend and variables.
3. Provision the VPC and EKS infrastructure.
4. Configure CPU and GPU worker capacity.
5. Validate NVIDIA GPU discovery.
6. Deploy vLLM and model-serving components.
7. Configure KServe and Envoy Gateway.
8. Deploy monitoring and alerting.
9. Validate authenticated inference.
10. Execute controlled performance benchmarks.
11. Configure KEDA and Karpenter.
12. Validate GPU scaling and consolidation.
13. Execute isolated incident experiments.
14. Preserve sanitized evidence.
15. Destroy temporary lab infrastructure.

This section describes the deployment workflow,
not a complete one-command installation guide.

Environment-specific configuration and component
dependencies must be reviewed before reproduction.

> Warning: EKS, GPU instances, NAT Gateways,
> storage and other AWS services can generate
> significant charges. Do not apply infrastructure
> or activate GPUs without reviewing the plan
> and cost implications.

---

## 20. Security and Operational Safety

The project incorporates:

- AWS Systems Manager administrative access.
- IAM-based infrastructure provisioning.
- Internal gateway exposure.
- Authenticated inference requests.
- Encrypted EBS model storage.
- Versioned model configuration.
- Controlled fault injection.
- Infrastructure teardown verification.
- Exclusion of credentials and raw evidence
  from Git tracking.

The repository excludes common sensitive files:

- Terraform state.
- Terraform variable files.
- Environment files.
- AWS credential directories.
- Kubernetes configuration files.
- Private keys.
- Secret manifests.
- Raw incident logs.
- Unsanitized benchmark result files.

Git ignore rules alone do not guarantee that
sensitive information is absent from repository
history.

A repository security audit is required before
public publication.

---

## 21. Known Limitations

V1 demonstrates a technically validated
production-style lab rather than a fully
production-ready commercial service.

Outstanding limitations include:

- Single-replica baseline does not provide
  high availability.
- Full 30-day SLO compliance not established.
- Three-day Prometheus retention.
- Latency SLO breaches during reactive scaling.
- GPU provisioning and model startup delays.
- No dedicated two-GPU steady-state benchmark.
- Graceful scale-down with active requests
  not independently validated.
- DCGM XID hardware telemetry unavailable.
- Exact cause of missing XID telemetry unconfirmed.
- Actual KV cache exhaustion not reproduced.
- Experimental batching configuration not promoted.
- Live 8192-context release not validated.
- Envoy overload protection not live-tested.
- Actual EBS failure and recovery not validated.
- Full automatic incident resolution delivery
  not established.
- Actual AWS billing savings not measured.
- Multi-replica capacity projections assume
  approximately linear scaling.

Missing XID telemetry is explicitly monitored
rather than represented as a healthy zero value.

See [DCGM XID telemetry limitation](docs/known-limitations/dcgm-xid-telemetry.md).

---

## 22. Infrastructure Teardown

Following technical validation, temporary
inference infrastructure was destroyed.

| Resource | Final recorded state |
|---|---|
| GPU EC2 instances | Terminated |
| Amazon EKS cluster | Deleted |
| Lab NAT Gateway | Deleted |
| Lab EBS volumes | Deleted |
| Terraform lab resources | 64 destroyed |
| Terraform lab state | Empty |
| ALB / NLB / Classic LB audit | None found in region |
| Local repository | Preserved |
| Incident evidence | Preserved |

The separate management environment and
bootstrap resources are outside the scope
of this workload teardown statement.

The inference platform is not currently
running as a publicly accessible service.

---

## 23. V2 Roadmap

The next iteration will investigate hybrid
inference and additional reliability controls.

Planned areas:

- Amazon Bedrock integration.
- LiteLLM unified inference gateway.
- Self-hosted and managed model routing.
- Provider fallback policies.
- Token-aware admission control.
- Per-tenant quotas and cost attribution.
- Warm GPU capacity strategies.
- Improved model initialization performance.
- Multi-replica availability validation.
- Sustained-load performance testing.
- Automated model release enforcement.
- Extended SLO measurement.
- GPU hardware telemetry improvements.
- Live overload protection validation.

These capabilities are roadmap items and
are not claimed as completed V1 features.

---

## 24. Project Status

| Milestone | Status |
|---|---|
| Infrastructure provisioning | Complete |
| GPU infrastructure validation | Complete |
| Standalone vLLM deployment | Complete |
| KServe and Envoy Gateway | Complete |
| Observability | Functionally complete |
| Performance benchmarking | Complete |
| Dynamic GPU autoscaling | Live validated |
| Incident engineering | 10 scenarios reviewed |
| Final authenticated inference | Validated |
| Temporary infrastructure teardown | Complete |
| Public documentation | In progress |
| Repository security audit | Pending |
| GitHub publication | Pending |
| Hybrid managed inference | Deferred to V2 |

**V1 technical completion: December 2, 2026.**

---

## 25. Technical Documentation

| Document | Description |
|---|---|
| [GPU scheduling](docs/architecture/gpu-scheduling.md) | GPU resource placement and scheduling |
| [Monitoring validation](docs/validation/level-6-monitoring.md) | Observability and alerting evidence |
| [Performance validation](docs/validation/level-7-performance.md) | Measured inference benchmarks |
| [Autoscaling validation](docs/validation/level-8-autoscaling.md) | Dynamic GPU lifecycle |
| [Incident postmortems](incidents/postmortems/) | Ten incident engineering scenarios |
| [Operational runbooks](runbooks/) | Troubleshooting and recovery procedures |
| [Release policies](releases/policies/) | Model release acceptance criteria |
| [Known telemetry limitation](docs/known-limitations/dcgm-xid-telemetry.md) | DCGM XID investigation |
| [Project state](PROJECT_STATE.md) | Historical implementation checkpoints |

---

## 26. Engineering Summary

This project demonstrates practical engineering
across the complete lifecycle of GPU-backed
LLM inference infrastructure:

Infrastructure provisioning, Kubernetes GPU
orchestration, model serving, performance
optimization, observability, SLO engineering,
dynamic capacity provisioning, incident
investigation, recovery validation and
infrastructure teardown.

The central engineering result is that
inference performance and GPU efficiency
can be improved through workload-aware
configuration and systematic measurement,
rather than relying exclusively on additional
hardware.

