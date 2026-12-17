# AWS DevSecOps Infrastructure Lab — Architecture

## 1. Project Overview

This project demonstrates a reusable AWS DevSecOps environment built with Terraform, security monitoring, Infrastructure as Code scanning, CI/CD automation, and Kubernetes security practices.

The infrastructure repository is maintained separately from the existing Employee Management System application.

## 2. Architecture Summary

AWS region: `us-east-1`

| Component | Purpose | Status |
|---|---|---|
| VPC | Isolated lab network | Terraform configuration validated |
| Public subnets | Public network tier | Terraform configuration validated |
| Private subnets | Private network tier | Terraform configuration validated |
| Internet Gateway | Public subnet routing | Terraform configuration validated |
| NAT Gateway | Private subnet outbound connectivity | Not configured |
| VPC Flow Logs | Network traffic visibility | Terraform configuration validated |
| IAM MFA role | MFA-protected inventory access | Terraform configuration validated |
| CloudTrail | AWS API audit logging | Terraform configuration validated |
| CloudWatch Logs | Centralized logging | Terraform configuration validated |
| S3 | Audit log and state storage | Terraform configuration validated |
| KMS | Encryption key management | Terraform configuration validated |
| GuardDuty | Threat detection | Terraform configuration validated |
| EKS | Managed Kubernetes | Not deployed |
| Kubernetes manifests | Sample application and security policies | Created and scanned |

Terraform validation is not equivalent to successful AWS deployment. Confirm actual AWS resource status independently.

## 3. Network Architecture

VPC CIDR:

`10.20.0.0/16`

### Public subnets

| Availability Zone | CIDR |
|---|---|
| us-east-1a | 10.20.1.0/24 |
| us-east-1b | 10.20.2.0/24 |
| us-east-1c | 10.20.3.0/24 |

### Private subnets

| Availability Zone | CIDR |
|---|---|
| us-east-1a | 10.20.11.0/24 |
| us-east-1b | 10.20.12.0/24 |
| us-east-1c | 10.20.13.0/24 |

### Routing design

Public route table:

- Local VPC routing.
- Default route through the Internet Gateway.
- Associated with public subnets.

Private route table:

- Local VPC routing only.
- No NAT Gateway.
- No direct internet route.

Public IP assignment on subnet launch is disabled.

Private subnets are intentionally isolated and do not currently have outbound internet connectivity.

## 4. Network Monitoring

VPC Flow Logs configuration includes:

- Traffic type: `ALL`.
- CloudWatch log group: `/aws/vpc/devsecops-lab`.
- Retention: 30 days.
- Encryption: AWS KMS.

Flow Logs provide network traffic visibility for monitoring and investigation.

## 5. IAM and MFA

The project defines an IAM role:

`DevSecOpsLabMFAAccess`

Security characteristics:

- MFA is required for role assumption.
- Maximum session duration is 3600 seconds.
- Permissions are limited to read-only infrastructure inventory.
- No infrastructure deployment permissions are granted by the role.

The IAM user must already have an MFA device configured for MFA-protected role assumption.

## 6. AWS CloudTrail

The CloudTrail configuration includes:

- Multi-region trail.
- Read and write management events.
- Global service events.
- Log file validation.
- S3 log destination.
- CloudWatch Logs integration.
- KMS encryption.

### Audit log storage

The configuration includes:

- S3 public access blocking.
- Bucket ownership controls.
- Bucket versioning.
- KMS server-side encryption.
- HTTPS-only bucket policy.
- Lifecycle management.

S3 lifecycle configuration:

- Current log objects expire after 180 days.
- Noncurrent object versions expire after 30 days.

CloudWatch Logs retention is configured for 30 days.

## 7. Amazon GuardDuty

The project defines a GuardDuty detector in `us-east-1`.

The detector is configured with foundational threat detection enabled.

Optional features such as S3 data events, EKS monitoring, EBS malware protection, RDS login events, and Lambda network logs are currently disabled in the Terraform configuration.

These optional features can be evaluated later based on security requirements and cost.

## 8. Terraform State Management

The project includes an S3 state bootstrap configuration.

The state bucket configuration includes:

- S3 state storage.
- Server-side encryption using SSE-S3.
- Bucket versioning.
- Public access blocking.
- Ownership controls.
- HTTPS-only bucket policy.

Selected Terraform environments use an S3 backend with native S3 state locking through:

`use_lockfile = true`

The bootstrap configuration maintains its own local state and must not use the bucket it creates as its own backend.

State files, backup files, plan files, and credentials must never be committed to Git.

### Deferred state-bucket improvements

The following security enhancements remain under review:

- S3 access logging.
- Customer-managed KMS encryption.
- Lifecycle configuration.
- Cross-region replication.
- Event notifications.

These are documented as deferred work rather than silently suppressed security findings.

## 9. CI/CD Security Architecture

The project includes a Jenkins pipeline at:

`ci-cd/jenkins/Jenkinsfile`

Current pipeline stages include:

1. Source checkout.
2. Tool availability checks.
3. Terraform formatting.
4. Terraform initialization without backend access.
5. Terraform validation.
6. Checkov security scanning.
7. Trivy filesystem scanning.
8. Security report archiving.

Kubernetes configuration scanning has been completed locally. Jenkins integration is a planned enhancement unless confirmed in the Jenkinsfile.

The pipeline does not contain an infrastructure deployment stage.

The pipeline must execute on a trusted Linux Jenkins agent.

Jenkins credentials must be stored in an approved credentials manager and must never be hardcoded in pipeline files.

## 10. Security Scanning

### Checkov

Checkov is used for Terraform infrastructure security scanning.

The full Terraform scan has been performed.

Some findings remain open or intentionally deferred. Review the reports and associated architectural decisions before considering them resolved.

### Trivy

Trivy is used for:

- Filesystem vulnerability scanning.
- Infrastructure misconfiguration scanning.
- Secret scanning.
- Kubernetes configuration scanning.

The Kubernetes configuration scan reported zero HIGH or CRITICAL misconfigurations across the four scanned resource files.

Reports are maintained in the `reports/` directory.

### SonarQube

SonarQube integration is a future enhancement for source-code quality and static analysis.

## 11. Kubernetes Security Architecture

The project includes locally maintained Kubernetes manifests under:

`kubernetes/base/`

### Application resources

- Namespace: `devsecops-lab`.
- Deployment: `nginx`.
- Replicas: 2.
- Service type: `ClusterIP`.
- NetworkPolicy: ingress restriction.

### Security controls

- Restricted Pod Security Standards.
- Non-root container execution.
- Read-only root filesystem.
- Privilege escalation disabled.
- All Linux capabilities dropped.
- RuntimeDefault seccomp profile.
- Service account token automount disabled.
- CPU and memory requests and limits.
- Readiness and liveness probes.
- Temporary writable directories mounted through `emptyDir`.

The manifests are composed using Kustomize.

Local rendering command:

```powershell
kubectl kustomize .\kubernetes\base
```

The rendered configuration is stored at:

`reports/kubernetes-rendered.yaml`

The configuration has been scanned using Trivy.

### EKS deployment status

No EKS cluster has been provisioned by this project.

Before deployment:

- Verify the NGINX image version and digest.
- Scan the container image for vulnerabilities.
- Confirm EKS compatibility.
- Enable compatible NetworkPolicy enforcement.
- Review IAM permissions and cluster access.
- Estimate AWS costs.

## 12. Cost Management

Potential cost sources include:

- KMS keys and requests.
- CloudWatch Logs ingestion and retention.
- S3 storage and requests.
- CloudTrail event processing.
- GuardDuty monitoring.
- EC2 and EBS resources.
- NAT Gateway.
- EKS cluster and worker resources.

No additional billable AWS infrastructure should be provisioned without reviewing costs and the Terraform plan.

## 13. Teardown and Cleanup

Before destroying resources:

1. Review all Terraform states.
2. Identify dependencies between infrastructure components.
3. Destroy dependent infrastructure before shared services.
4. Preserve the Terraform state bucket until all other states are safely removed.
5. Empty versioned S3 buckets before deletion.
6. Schedule KMS key deletion only after confirming dependencies.
7. Verify CloudTrail and GuardDuty resources.
8. Review AWS billing.
9. Decide the disposition of the separate EMS infrastructure.

Never delete Terraform state storage before confirming that all dependent environments have been safely handled.

## 14. Project Status

### Completed locally

- Terraform configurations created and validated.
- Terraform formatting checks completed.
- Checkov Terraform scanning performed.
- Trivy filesystem scanning performed.
- Jenkins security pipeline created.
- Kubernetes manifests created.
- Kubernetes manifests rendered with Kustomize.
- Trivy Kubernetes configuration scan completed.
- Security reports generated.
- Git ignore rules configured for Terraform state and plan files.

### Remaining work

- Confirm actual AWS deployment status.
- Integrate Kubernetes scanning into Jenkins.
- Scan and update the container image.
- Review deferred S3 security findings.
- Improve automated security reporting.
- Add operational documentation.
- Review repository contents before publication.

## 15. Repository Structure

```text
DevSecOps-Lab/
├── terraform/
│   ├── checkov-lab/
│   ├── cloudtrail/
│   ├── environments/
│   │   └── dev/
│   ├── guardduty/
│   ├── iam-mfa/
│   ├── modules/
│   └── state-bootstrap/
├── ci-cd/
│   └── jenkins/
│       └── Jenkinsfile
├── kubernetes/
│   └── base/
├── scripts/
├── reports/
├── security-reports/
├── documentation/
│   └── architecture.md
├── .gitignore
└── README.md
```

## 16. Important Security Notice

The existing EMS application and its infrastructure are separate from this project.

The EC2 Jenkins host associated with that environment has exhibited suspicious process activity and must be treated as potentially compromised until investigated and recovered.

Do not use that Jenkins server for builds, credential entry, or deployments until it has been investigated and recovered.

Local development and validation of this repository can continue independently.
