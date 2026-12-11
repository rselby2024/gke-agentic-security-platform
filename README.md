# Governed Multi-Agent Security Platform on GKE

Public portfolio repository: https://github.com/rselby2024/gke-agentic-security-platform

A cloud-native, zero-trust security automation platform on Google Kubernetes Engine (GKE) Autopilot. It detects, investigates, governs, and remediates threats across Kubernetes workloads, with a human approval gate before any controlled action.

This repository is being built in small pieces. The directory layout is in place. Implementation lands only as each piece is approved, and this README is updated to match.

## Anchor mental model

```text
OS eBPF -> Node COS -> Pod IP -> NetworkPolicy Deny -> VPC Private -> Managed Service -> Back
```

Traffic and trust stay inside that path: kernel telemetry on Container-Optimized OS, pod identity, default-deny network policy, a private VPC, and managed Google APIs reached through Private Google Access.

## Architecture

Event-driven agents share one path from signal to evidence:

1. **Runtime and scanning telemetry.** Falco (eBPF kernel syscalls), Trivy (vulnerability scanning), and Prowler (CSPM) emit findings.
2. **Event bus.** Pub/Sub carries events on 8 isolated topics, each with its own dead-letter queue. Publishers and subscribers reach Pub/Sub through Private Google Access (`199.36.153.8/30:443`).
3. **AI investigation.** The IR Analyst agent calls Vertex AI (Gemini 2.5) and must return JSON that matches a strict response schema.
4. **Governance.** An Open Policy Agent (OPA) Rego sidecar evaluates each decision as `DENY`, `PERMIT`, or `REQUIRE_APPROVAL`.
5. **Human approval.** Approvals are signed with Cloud KMS asymmetric keys (`EC_SIGN_P256_SHA256`). Nonce and expiration checks reject replayed approvals.
6. **Controlled execution.** An MCP Gateway (mTLS on port 8443) fronts an MCP Server (FastMCP). Kubernetes RBAC for remediation is limited to the `app01` namespace.
7. **Audit and evidence.** Firestore holds workflow state. BigQuery dataset `agentic_governance_evidence` stores the immutable audit trail.

```text
Falco / Trivy / Prowler
        |
     Pub/Sub
        |
  IR Analyst (Vertex AI, schema-bound JSON)
        |
  OPA  -- DENY | PERMIT | REQUIRE_APPROVAL
        |
  Approval (Cloud KMS signature, nonce, expiration)
        |
  MCP Gateway (mTLS :8443) -> MCP Server -> app01
        |
  Firestore state + BigQuery evidence
```

## Stack

| Area | Choices |
| --- | --- |
| Infrastructure | Terraform, GCP VPC, GKE Autopilot private cluster, Private Google Access |
| Security and identity | Dataplane V2 (Cilium eBPF), Workload Identity, Cloud KMS, Secret Manager, NetworkPolicies |
| Registry and runtime | Artifact Registry, Docker, Kubernetes |
| Application | Python 3.11, FastAPI, FastMCP, Jinja2, OPA Rego |

### Namespaces

`ai-agents`, `ai-governance`, `mcp-gateway`, `mcp`, `app01`, `security`, `shared-services`, `falco`

## Repository layout

Directories exist. Source, manifests, and Terraform modules are added as each piece is built.

```text
terraform/
  _shared/                shared Terraform inputs and conventions
  01-foundation/          private VPC, Private Google Access, Autopilot cluster
  02-messaging/           Pub/Sub topics and dead-letter queues
  03-security-sources/    scanner identities, logging sink, optional SCC export
  05-remediation/         KMS, approval, and execution-plane infrastructure
src/                      agent and service code
  event-aggregator/ observer/ correlation/ ir-analyst/
  governance/policies/    OPA Rego
  approval/ remediation/ reporting/
  mcp-gateway/ mcp-server/
  broken-app/             app01 workload used as the remediation target
  shared/
docker/                   image build context per service (mirrors src/)
k8s-manifests/
  01-foundation/
  02-security-sources/    falco/ trivy/ prowler/
  03-agents/              one directory per agent
  04-remediation/         mcp-gateway/ mcp-server/
  05-app/app01/
schemas/                  JSON schemas, including the IR Analyst response contract
docs/architecture/        design notes
docs/runbooks/            operator procedures
scripts/
.github/
```

## Foundation

`terraform/01-foundation` is the first stack. State stays on the machine that runs Terraform. Copy `terraform.tfvars.example` to `terraform.tfvars`, then run `terraform init` and `terraform plan` from that directory. Apply uses Application Default Credentials and creates a billable Autopilot cluster.

The stack builds:

- VPC `agentic-security-vpc`, subnet `10.0.0.0/20`, pod range `10.4.0.0/14`, service range `10.8.0.0/20`, Private Google Access, and subnet flow logs.
- Cloud Router and egress-only Cloud NAT.
- Private DNS for `googleapis.com`, `gcr.io`, and `pkg.dev`, pointed at `199.36.153.8/30` (`private.googleapis.com`).
- Egress allow for that VIP, for `34.126.0.0/18` (Google APIs that connect directly), and for the control plane on tcp/443. Remaining ingress and egress to `0.0.0.0/0` are denied at the lowest priority, so GKE-managed rules still match first.
- DNS query logging.
- A regional private Autopilot cluster with Workload Identity and a private control-plane endpoint. Autopilot runs Dataplane V2. The endpoint accepts traffic from the node subnet and the pod range.

`kubectl` from a laptop needs a later path onto the VPC. Cluster deletion protection is on. Set `deletion_protection` to false before a destroy.

## Security sources

`terraform/03-security-sources` is the cloud identity for Falco, Trivy, and Prowler. Apply the messaging stack first so the `raw-security-events` topic exists. This stack has its own local state and does not create that topic.

The stack builds:

- Service accounts `agentic-security-falco`, `agentic-security-trivy`, and `agentic-security-prowler`.
- Workload Identity for `falco/falco`, `security/trivy`, and `security/prowler`.
- Publisher permission on `raw-security-events` only. No service account keys are created.
- Read-only project roles for Prowler: `roles/viewer`, `roles/iam.securityReviewer`, `roles/serviceusage.serviceUsageConsumer`, `roles/cloudasset.viewer`, and a custom role for `storage.buckets.getIamPolicy`.
- A Cloud Logging sink for Admin Activity, System Event, GKE cluster warnings, and warning-or-higher container logs from the platform namespaces.
- Security Command Center export, off unless `enable_scc_notifications` is true.

Scanner manifests are not in this stack. The foundation egress policy still blocks pulls from public registries.

## Status

Foundation and security-source Terraform are written and have not been applied. The Pub/Sub bus is on a separate branch. KMS, Firestore, Secret Manager, BigQuery, Artifact Registry, application code, manifests, and schemas are still unwritten.
