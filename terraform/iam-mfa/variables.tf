variable "iam_user_name" {
  description = "Existing IAM user allowed to assume the MFA-protected role"
  type        = string
  default     = "aws_rama"
}

variable "role_name" {
  description = "Name of the MFA-protected IAM role"
  type        = string
  default     = "DevSecOpsLabMFAAccess"
}
