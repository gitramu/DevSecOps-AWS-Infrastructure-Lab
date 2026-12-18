# AWS DevSecOps Infrastructure Lab — Architecture

## 1. Project Overview

This project is a DevSecOps lab focused on building and validating secure AWS infrastructure using Terraform, security scanning tools, Jenkins CI/CD, and Kubernetes manifests.

**Important:** Terraform configurations and Kubernetes manifests have been validated locally. This documentation does not claim that AWS infrastructure or an EKS cluster has been deployed.

## 2. Project Status

| Component | Current status |
|---|---|
| Terraform configurations | Initialized and validated |
| AWS VPC | Configuration prepared |
| IAM MFA role | Configuration prepared |
| AWS CloudTrail | Configuration prepared |
| Amazon GuardDuty | Configuration prepared |
| Terraform state bootstrap | Configuration validated |
| Checkov | Security scans completed |
| Trivy | Filesystem and Kubernetes configuration scans completed |
| Jenkins | Pipeline configured; no deployment stage |
| Kubernetes | Manifests created and locally validated |
| Amazon EKS | Not deployed |

## 3. AWS Network Architecture

The planned VPC uses CIDR range `10.20.0.0/16` in `us-east-1`.

### Public subnets

| Availability Zone | CIDR |
|---|---|
| us-east-1a | 10.20.1.0/24 |
| us-east-1b | 10.20.2.0/24 |
| us-east-1c | 10.20.3.0/24 |

The public route table is configured to route internet-bound traffic through an Internet Gateway.

### Private subnets

| Availability Zone | CIDR |
|---|---|
| us-east-1a | 10.20.11.0/24 |
| us-east-1b | 10.20.12.0/24 |
| us-east-1c | 10.20.13.0/24 |

Private subnets do not currently have a NAT Gateway or internet-bound route. This keeps them isolated.

### VPC security monitoring

VPC Flow Logs are configured to send traffic logs to CloudWatch Logs:

- Log group: `/aws/vpc/devsecops-lab`
- Retention: 30 days
- Encryption: AWS KMS
- Traffic type: ALL

## 4. IAM and MFA Architecture

The IAM MFA module configures a role named `DevSecOpsLabMFAAccess`.

Security controls include:

- Trust policy restricted to the configured IAM user.
- Role assumption requires `aws:MultiFactorAuthPresent=true`.
- Maximum session duration: 1 hour.
- Permissions limited to identity and EC2/VPC read-only inventory operations.

The IAM user must already have an MFA device configured. This role does not enroll or configure an MFA device.

## 5. CloudTrail Architecture

The CloudTrail configuration includes:

- Multi-region trail.
- Read and write management events.
- Global service events.
- Log file validation.
- Dedicated S3 log bucket.
- KMS encryption.
- CloudWatch Logs integration.
- S3 public access blocking and bucket ownership enforcement.
- HTTPS-only bucket policy.
- S3 versioning and lifecycle configuration.

The current CloudWatch Logs retention is 30 days.

## 6. GuardDuty Architecture

Amazon GuardDuty detector configuration is included and enables the core detector.

Optional protection features are currently disabled to keep the lab scope and potential costs controlled. These can be enabled when the corresponding AWS services are introduced.

## 7. Terraform State Security

The state-bootstrap configuration creates an S3 bucket intended for remote Terraform state.

Implemented controls include:

- S3 bucket versioning.
- S3 public