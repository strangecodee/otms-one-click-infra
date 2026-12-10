# Remote state backend (created once via terraform/bootstrap).
# Uses Terraform 1.10+ S3 native state locking (use_lockfile = true) — no DynamoDB needed.
# Pass values via -backend-config flags in Jenkins or uncomment below for local runs:
#
# terraform {
#   backend "s3" {
#     bucket       = "otms-tf-state-<ACCOUNT_ID>-ap-south-1"
#     key          = "dev/terraform.tfstate"
#     region       = "ap-south-1"
#     use_lockfile = true
#     encrypt      = true
#   }
# }

terraform {
  backend "s3" {}
}

