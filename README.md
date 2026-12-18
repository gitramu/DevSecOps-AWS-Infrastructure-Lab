# AWS DevSecOps Infrastructure Lab

A hands-on DevSecOps project focused on building, securing, monitoring, and validating AWS infrastructure using Infrastructure as Code (IaC), automated security scanning, and CI/CD practices.

## AWS DevSecOps Architecture

![AWS DevSecOps Architecture](documentation/architecture.png)

> **Note:** This diagram represents the conceptual architecture and security design of the lab. Optional services and components are not necessarily deployed.

## Project Overview

This project demonstrates how DevSecOps principles can be applied to AWS infrastructure.

It combines Terraform-based infrastructure management, automated security scanning, CI/CD automation, identity and access management, logging, and threat detection.

The primary objective is to integrate security checks into the infrastructure delivery workflow rather than treating security as a final step.

## Technology Stack

| Category | Tools and Services |
|---|---|
| Cloud Platform | Amazon Web Services (AWS) |
| Infrastructure as Code | Terraform |
| CI/CD | Jenkins |
| Source Control | Git, GitHub |
| IaC Security | Checkov |
| Vulnerability and Configuration Scanning | Trivy |
| Cloud Audit Logging | AWS CloudTrail |
| Threat Detection | Amazon GuardDuty |
| Monitoring | Amazon CloudWatch |
| Identity and Access Management | AWS IAM, MFA |
| Container Security | Docker, Kubernetes concepts |
| Operating System | Windows 11 |

## AWS Infrastructure and Security

The Terraform configurations cover several AWS infrastructure and security areas:

- **Networking:** VPC and subnet design.
- **IAM and MFA:** Identity and access management configurations.
- **CloudTrail:** AWS account activity logging.
- **GuardDuty:** Threat detection configuration.
- **S3:** Storage configurations for lab resources and Terraform state.
- **State Management:** Remote Terraform state infrastructure.

Additional services, such as NAT Gateway and Amazon EKS, are optional design considerations and should not be interpreted as deployed resources.

## Infrastructure as Code

Terraform is used to define and validate infrastructure configurations.

The project separates configurations into individual directories to make infrastructure components easier to manage.

Terraform workflow:

1. Initialize Terraform.
2. Format Terraform files.
3. Validate configuration syntax.
4. Run infrastructure security checks.
5. Review findings before any deployment.

**Important:** Terraform validation does not mean infrastructure has been deployed. Deployment requires a separately reviewed and approved Terraform apply operation.

## DevSecOps CI/CD Pipeline

Jenkins automates infrastructure validation and security scanning.

The pipeline includes the following stages:

1. **Checkout:** Retrieve the project source code from GitHub.
2. **Check Tools:** Verify Terraform, Checkov, and Trivy installations.
3. **Terraform Format:** Check formatting consistency.
4. **Terraform Validate:** Validate Terraform configurations.
5. **Checkov Security Scan:** Identify infrastructure misconfigurations.
6. **Trivy Filesystem Scan:** Scan project files for vulnerabilities, misconfigurations, and exposed secrets.
7. **Security Quality Gate:** Evaluate scan results.
8. **Archive Reports:** Preserve generated security reports as Jenkins build artifacts.

Security scanning is intended to identify issues before infrastructure deployment.

## Security Best Practices

The project explores the following security practices:

- Least-privilege IAM permissions.
- Multi-factor authentication.
- Encryption of sensitive infrastructure data.
- Centralized audit logging.
- Threat detection and monitoring.
- Terraform configuration security scanning.
- Vulnerability and secret scanning.
- Secure handling of Terraform state.
- Avoiding hardcoded credentials and secrets.

## Kubernetes Security

The project also explores container and Kubernetes security concepts, including:

- Non-root containers.
- Read-only root filesystems.
- Kubernetes namespaces.
- Pod security restrictions.
- Network policies.
- Resource limits.

Kubernetes and EKS components are optional lab extensions unless explicitly configured and deployed.

## Repository Structure

```text
DevSecOps-AWS-Infrastructure-Lab/
│
├── documentation/
│   ├── architecture.md
│   └── architecture.png
│
├── terraform/
│   ├── checkov-lab/
│   ├── cloudtrail/
│   ├── environments/
│   │   └── dev/
│   ├── guardduty/
│   ├── iam-mfa/
│   └── state-bootstrap/
│
├── ci-cd/
│   └── jenkins/
│       └── Jenkinsfile
│
├── README.md
└── .gitignore
```

## Running the Terraform Validation

From the project root directory:

```powershell
terraform -chdir=terraform/environments/dev init -backend=false
```

Validate the configuration:

```powershell
terraform -chdir=terraform/environments/dev validate
```

Check formatting:

```powershell
terraform fmt -check -recursive terraform
```

These commands validate configuration locally. They do not deploy AWS resources.

## Jenkins Pipeline

The Jenkins pipeline is defined in:

```text
ci-cd/jenkins/Jenkinsfile
```

The pipeline retrieves source code from GitHub and executes Terraform validation and security scanning stages.

Security reports are archived as Jenkins build artifacts for review.

## Project Goals

- Understand AWS infrastructure security.
- Practice Terraform-based infrastructure management.
- Integrate security scanning into CI/CD.
- Identify and remediate infrastructure misconfigurations.
- Understand cloud logging and threat detection.
- Apply DevSecOps principles to infrastructure delivery.

## Cost and Security Considerations

AWS resources can incur charges even in a learning environment.

Before deploying infrastructure:

- Review AWS pricing.
- Understand resource dependencies.
- Configure budgets and billing alerts.
- Avoid unnecessary always-on resources.
- Review Terraform plans before applying changes.
- Never commit AWS credentials, private keys, or sensitive state files.

Always destroy lab resources when they are no longer required, after verifying that doing so is safe.

## Learning Outcomes

This project provides practical experience with:

- AWS cloud infrastructure.
- Terraform and Infrastructure as Code.
- Jenkins CI/CD automation.
- Checkov and Trivy security scanning.
- AWS IAM and security controls.
- CloudTrail and GuardDuty.
- Infrastructure security assessment.
- Git and GitHub workflows.

## Disclaimer

This repository is intended for educational and practical DevSecOps learning.

The architecture diagram illustrates a conceptual design. Not every component shown is necessarily deployed or operational. Review Terraform configurations and AWS resources independently before assuming deployment status.

---

**Author:** DevSecOps AWS Infrastructure Lab  
**Repository:** [GitHub Project](https://github.com/gitramu/DevSecOps-AWS-Infrastructure-Lab)