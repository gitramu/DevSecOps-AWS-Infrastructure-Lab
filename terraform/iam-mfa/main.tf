data "aws_iam_user" "lab_user" {
  user_name = var.iam_user_name
}

resource "aws_iam_role" "mfa_access" {
  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = data.aws_iam_user.lab_user.arn
        }
        Action = "sts:AssumeRole"
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      }
    ]
  })

  max_session_duration = 3600

  tags = {
    Name      = var.role_name
    ManagedBy = "Terraform"
    Purpose   = "MFA-protected DevSecOps lab CLI access"
  }
}

resource "aws_iam_policy" "lab_permissions" {
  name        = "DevSecOpsLabMFAPermissions"
  description = "Minimal permissions for verifying MFA-protected role access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "VerifyAssumedIdentity"
        Effect = "Allow"
        Action = [
          "sts:GetCallerIdentity"
        ]
        Resource = "*"
      },
      {
        Sid    = "ReadEC2AndVPCInventory"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeVolumes",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeRouteTables",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeNetworkAcls",
          "ec2:DescribeTags"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name      = "DevSecOpsLabMFAPermissions"
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "lab_permissions" {
  role       = aws_iam_role.mfa_access.name
  policy_arn = aws_iam_policy.lab_permissions.arn
}

output "mfa_role_arn" {
  description = "ARN of the MFA-protected IAM role"
  value       = aws_iam_role.mfa_access.arn
}
