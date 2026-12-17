
resource "awscc_guardduty_detector" "main" {
  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"

  features = [
    {
      name   = "S3_DATA_EVENTS"
      status = "DISABLED"
    },
    {
      name   = "EKS_AUDIT_LOGS"
      status = "DISABLED"
    },
    {
      name   = "EBS_MALWARE_PROTECTION"
      status = "DISABLED"
    },
    {
      name   = "RDS_LOGIN_EVENTS"
      status = "DISABLED"
    },
    {
      name   = "LAMBDA_NETWORK_LOGS"
      status = "DISABLED"
    },
    {
      name   = "EKS_RUNTIME_MONITORING"
      status = "DISABLED"
    },
    {
      name   = "AI_PROTECTION"
      status = "DISABLED"
    },
    {
      name   = "AI_ANALYST"
      status = "DISABLED"
    }
  ]

  tags = [
    {
      key   = "Name"
      value = "devsecops-lab-guardduty"
    },
    {
      key   = "Project"
      value = "DevSecOps-Lab"
    },
    {
      key   = "Environment"
      value = "Learning"
    },
    {
      key   = "ManagedBy"
      value = "Terraform"
    }
  ]
}
