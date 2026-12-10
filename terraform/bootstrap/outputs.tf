output "tf_state_bucket_name" {
  description = "S3 bucket name for Terraform remote state (with S3 native locking)"
  value       = aws_s3_bucket.tf_state.bucket
}

output "ansible_ssm_bucket_name" {
  description = "S3 bucket name for Ansible AWS SSM file transfers"
  value       = aws_s3_bucket.ansible_ssm.bucket
}

