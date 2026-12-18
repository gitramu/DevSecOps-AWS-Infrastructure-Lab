# AWS DevSecOps Infrastructure Lab

A hands-on DevSecOps project demonstrating AWS infrastructure security, Infrastructure as Code (IaC), automated security scanning, CI/CD integration, and Kubernetes security best practices.

The project uses Terraform to define AWS infrastructure and integrates Jenkins, Checkov, and Trivy to introduce security checks into the development workflow.

> **Project status:** Local development and validation are in progress. Terraform validation and security scans have been performed. Successful deployment of the complete infrastructure to AWS has not been established.

## 1. Project Objectives

- Build reusable AWS infrastructure using Terraform.
- Apply cloud security best practices to networking, IAM, logging, and storage.
- Automate Terraform validation through Jenkins.
- Identify infrastructure misconfigurations using Checkov and Trivy.
- Apply Kubernetes security controls to application manifests.
- Generate security reports for review and remediation.
- Demonstrate security integration throughout a DevSecOps workflow.

## 2. Technology Stack

| Category | Technologies |
|---|---|
| Cloud Platform | AWS |
| Infrastructure as Code | Terraform |
| CI/CD | Jenkins |
| IaC Security | Checkov |
| Vulnerability and Misconfiguration Scanning | Trivy |
| Container Orchestration | Kubernetes |
| Kubernetes Configuration | YAML, Kustomize |
| Source Control | Git, GitHub |
| Operating Environment | Windows 11, Git Bash |

## 3. Architecture Overview

The project is organized into three main security areas:

1. **AWS infrastructure:** Network isolation, IAM, CloudTrail, CloudWatch, S3, KMS, and GuardDuty.
2. **CI/CD security:** Jenkins pipeline with Terraform formatting, validation, Checkov, and Trivy.
3. **Kubernetes security:** Hardened application manifests, restricted pod security settings, and network policies.

AWS region configured in the Terraform project: `us-east-1`.

### AWS DevSecOps Architecture Diagram

![AWS DevSecOps Architecture](documentation/architecture.png)

### Architecture components

| Component | Purpose | Current status |
|---|---|---|
| VPC | Isolated lab network | Configuration created and validated |
| Public subnets | Public network tier | Configuration created and validated |
| Private subnets | Private network tier | Configuration created and validated |
| Internet Gateway | Public subnet connectivity | Configuration created and validated |
| NAT Gateway | Private outbound connectivity | Not configured |
| VPC Flow Logs | Network traffic monitoring | Configuration created and validated |
| IAM MFA role | MFA-protected inventory access | Configuration created and validated |
| CloudTrail | AWS API audit logging | Configuration created and validated |
| CloudWatch Logs | Centralized logging | Configuration created and validated |
| S3 | Audit log and Terraform state storage | Configuration created and validated |
| KMS | Encryption key management | Configuration created and validated |
| GuardDuty | Threat detection | Configuration created and validated |
| EKS | Managed Kubernetes | Not deployed |
| Kubernetes manifests | Application and security policies | Created and scanned |

**Note:** Terraform formatting and validation do not prove that AWS resources have been deployed successfully.

## 4. AWS Network Architecture

VPC CIDR:

```text
10.20.0.0/16
```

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

**Public route table**
- Local VPC routing.
- Default route through the Internet Gateway.
- Associated with public subnets.

**Private route table**
- Local VPC routing only.
- No NAT Gateway.
- No direct internet route.

Public IP assignment on subnet launch is disabled.

Private subnets are intentionally isolated and currently have no configured outbound internet connectivity.

## 5. Network Monitoring

VPC Flow Logs configuration includes:

- Traffic type: `ALL`
- CloudWatch log group: `/aws/vpc/devsecops-lab`
- Retention: 30 days
- Encryption: AWS KMS

Flow Logs provide network traffic visibility to support monitoring and security investigations.

## 6. IAM and MFA Security

The project defines the IAM role:

`DevSecOpsLabMFAAccess`

Security characteristics:

- MFA is required for role assumption.
- Maximum session duration: 3600 seconds.
- Permissions are restricted to read-only infrastructure inventory.
- The role does not grant infrastructure deployment permissions.

An IAM user must already have an MFA device configured for MFA-protected role assumption.

## 7. AWS CloudTrail and Audit Logging

The CloudTrail configuration includes:

- Multi-region trail.
- Read and write management events.
- Global service events.
- Log file validation.
- S3 log destination.
- CloudWatch Logs integration.
- KMS encryption.

### Audit log storage

The S3 configuration includes:

- Public access blocking.
- Bucket ownership controls.
- Versioning.
- KMS server-side encryption.
- HTTPS-only bucket policy.
- Lifecycle management.

Configured lifecycle rules:

- Current log objects expire after 180 days.
- Noncurrent object versions expire after 30 days.
- CloudWatch Logs retention is configured for 30 days.

## 8. Amazon GuardDuty

The project defines a GuardDuty detector in `us-east-1`.

Foundational threat detection is enabled in the Terraform configuration.

Optional features such as S3 data events, EKS monitoring, EBS malware protection, RDS login events, and Lambda network logs are currently disabled.

These features can be evaluated later based on security requirements and AWS costs.

## 9. Terraform State Management

The project includes an S3 state-bootstrap configuration.

The state bucket configuration includes:

- S3 state storage.
- SSE-S3 encryption.
- Bucket versioning.
- Public access blocking.
- Ownership controls.
- HTTPS-only bucket policy.

Selected Terraform environments use an S3 backend with native S3 state locking:

```hcl
use_lockfile = true
```

The bootstrap configuration maintains its own local state and does not use the bucket it creates as its own backend.

State files, backup files, plan files, and credentials must never be committed to Git.

### Deferred improvements

The following state-bucket security enhancements remain under review:

- S3 access logging.
- Customer-managed KMS encryption.
- Lifecycle configuration.
- Cross-region replication.
- Event notifications.

These items are documented for future evaluation rather than treated as completed controls.

## 10. Jenkins CI/CD Security Pipeline

Pipeline location:

`ci-cd/jenkins/Jenkinsfile`

Current pipeline stages:

1. Source checkout from GitHub.
2. Tool availability checks.
3. Terraform formatting.
4. Terraform initialization without backend access.
5. Terraform validation.
6. Checkov Terraform security scanning.
7. Trivy filesystem scanning.
8. Security report archiving.

### Security tools

**Checkov**
- Scans Terraform infrastructure configuration.
- Identifies insecure infrastructure settings.
- Generates JSON security reports.

**Trivy**
- Scans filesystem contents.
- Checks infrastructure misconfigurations.
- Detects secrets.
- Supports vulnerability scanning.

### Jenkins environment

The local Jenkins environment has been configured on Windows 11 using Git Bash to execute shell-based pipeline steps.

The pipeline does not contain an AWS infrastructure deployment stage.

Jenkins credentials should be stored in an approved credentials manager and must never be hardcoded in pipeline files.

**Current limitation:** Security findings have been detected during pipeline execution. The final quality-gate behavior is still being reviewed and must be corrected and verified before claiming that the pipeline reliably blocks failed security scans.

## 11. Kubernetes Security

Kubernetes manifests are maintained under:

`kubernetes/base/`

### Application resources

- Namespace: `devsecops-lab`
- Deployment: `nginx`
- Replicas: 2
- Service type: `ClusterIP`
- NetworkPolicy: ingress restriction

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
- Temporary writable directories using `emptyDir`.

The manifests are composed using Kustomize.

Render the manifests locally:

```powershell
kubectl kustomize .\kubernetes\base
```

Rendered configuration:

`reports/kubernetes-rendered.yaml`

The Kubernetes configuration scan using Trivy reported zero HIGH or CRITICAL misconfigurations across four scanned resource files.

### EKS deployment status

No EKS cluster has been provisioned by this project.

Before a future deployment:

- Verify the NGINX image version and digest.
- Scan the container image for vulnerabilities.
- Confirm EKS compatibility.
- Enable compatible NetworkPolicy enforcement.
- Review IAM permissions and cluster access.
- Estimate AWS costs.

## 12. Security Scanning and Reporting

Security reports are generated to help identify and investigate misconfigurations.

| Tool | Scan purpose |
|---|---|
| Checkov | Terraform IaC security |
| Trivy | Filesystem security |
| Trivy | Kubernetes configuration security |

The Jenkins pipeline archives reports under:

`security-reports/`

Local reports are maintained under:

`reports/`

Security findings must be reviewed and remediated according to their severity, impact, and architectural requirements.

A generated report is evidence of a scan, not proof that every security control has passed.

## 13. Cost Management

Potential AWS cost sources include:

- KMS keys and requests.
- CloudWatch Logs ingestion and retention.
- S3 storage and requests.
- CloudTrail event processing.
- GuardDuty monitoring.
- EC2 and EBS resources.
- NAT Gateway.
- EKS cluster and worker resources.

No additional billable AWS infrastructure should be provisioned without reviewing the Terraform plan and estimated costs.

## 14. Repository Structure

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
│   ├── architecture.md
│   └── architecture.png
├── .gitignore
└── README.md
```

## 15. Project Progress

### Completed locally

- Terraform configurations created.
- Terraform formatting and validation performed.
- Checkov Terraform scanning performed.
- Trivy filesystem scanning performed.
- Jenkins security pipeline created.
- Kubernetes manifests created.
- Kubernetes manifests rendered using Kustomize.
- Trivy Kubernetes configuration scan completed.
- Security reports generated and archived.
- Git ignore rules configured for Terraform state and plan files.

### Planned improvements

- Correct and verify the Jenkins security quality gate.
- Review and remediate relevant Checkov and Trivy findings.
- Integrate Kubernetes scanning into Jenkins.
- Scan and update the container image.
- Evaluate deferred S3 security controls.
- Improve automated security reporting.
- Add architecture diagrams and operational documentation.
- Confirm AWS deployment status before documenting any resources as deployed.

## 16. Teardown and Cleanup

Before destroying infrastructure:

1. Review all Terraform states.
2. Identify dependencies between infrastructure components.
3. Destroy dependent infrastructure before shared services.
4. Preserve the Terraform state bucket until dependent states are safely removed.
5. Empty versioned S3 buckets before deletion.
6. Schedule KMS key deletion only after confirming dependencies.
7. Verify CloudTrail and GuardDuty resources.
8. Review AWS billing.
9. Handle any separate application infrastructure independently.

Never delete Terraform state storage before confirming that all dependent environments have been safely handled.

## 17. Important Security Notice

The Employee Management System (EMS) application and its infrastructure are separate from this repository.

This project is maintained independently. Do not reuse credentials, infrastructure access, or potentially compromised build environments from unrelated projects.

Use trusted development environments and verify the security of Jenkins hosts before entering credentials or running deployments.

## 18. Interview Discussion Points

This project provides practical topics to discuss during DevSecOps and AWS DevOps interviews:

- How Terraform helps implement Infrastructure as Code.
- Why public and private subnets are separated.
- How VPC Flow Logs support network monitoring.
- Why MFA is important for privileged IAM access.
- How CloudTrail supports AWS auditing.
- How S3 versioning and state locking protect Terraform state.
- How Checkov detects IaC security misconfigurations.
- How Trivy supports filesystem and Kubernetes security scanning.
- How Jenkins automates validation and security checks.
- Why a security quality gate should block builds when defined security requirements are not met.
- Why infrastructure deployment and validation are separate activities.

---

**Disclaimer:** This repository is a learning and demonstration project. Review all configurations, permissions, costs, and security findings before using them in a production environment.