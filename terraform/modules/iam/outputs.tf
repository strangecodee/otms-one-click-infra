output "instance_profile_name" {
  description = "IAM instance profile name for EC2 instances"
  value       = aws_iam_instance_profile.ec2_ssm.name
}

output "instance_profile_arn" {
  description = "IAM instance profile ARN for EC2 instances"
  value       = aws_iam_instance_profile.ec2_ssm.arn
}

output "role_arn" {
  description = "IAM role ARN"
  value       = aws_iam_role.ec2_ssm.arn
}

