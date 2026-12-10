locals {
  name_prefix = "${var.environment}-${var.project_name}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# 1. KMS Encryption Key
module "kms" {
  source      = "../../modules/kms"
  name_prefix = local.name_prefix
  tags        = local.common_tags
}

# 2. Multi-AZ VPC (ap-south-1a & ap-south-1b, 4 subnet tiers)
module "vpc" {
  source             = "../../modules/vpc"
  name_prefix        = local.name_prefix
  azs                = ["${var.aws_region}a", "${var.aws_region}b"]
  single_nat_gateway = var.single_nat_gateway
  tags               = local.common_tags
}

# 3. Least-Privilege Security Groups (matches SG Matrix)
module "security_groups" {
  source      = "../../modules/security-groups"
  name_prefix = local.name_prefix
  vpc_id      = module.vpc.vpc_id
  tags        = local.common_tags
}

# 4. IAM Role & Profile for EC2 (SSM + CloudWatch + Ansible S3)
module "iam" {
  source                  = "../../modules/iam"
  name_prefix             = local.name_prefix
  ansible_ssm_bucket_name = var.ansible_ssm_bucket_name
  tags                    = local.common_tags
}

# 5. Multi-AZ Application Load Balancer + 5 Path-Based Target Groups
module "alb" {
  source              = "../../modules/alb"
  name_prefix         = local.name_prefix
  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  alb_sg_id           = module.security_groups.alb_sg_id
  acm_certificate_arn = var.acm_certificate_arn
  tags                = local.common_tags
}

# 6. AWS WAF attached to ALB
module "waf" {
  source      = "../../modules/waf"
  name_prefix = local.name_prefix
  alb_arn     = module.alb.alb_arn
  tags        = local.common_tags
}

# 7. Route 53 Alias Record (created when hosted_zone_id & domain_name are set)
module "dns" {
  source         = "../../modules/dns"
  hosted_zone_id = var.hosted_zone_id
  domain_name    = var.domain_name
  alb_dns_name   = module.alb.alb_dns_name
  alb_zone_id    = module.alb.alb_zone_id
}

# 8. Compute ASGs: Frontend (Private A1/B1) + 4 Backend Microservices (Private A2/B2)
locals {
  asg_services = {
    frontend     = { subnets = module.vpc.frontend_subnet_ids, min = 2, max = 4, desired = 2 }
    employee     = { subnets = module.vpc.backend_subnet_ids, min = 2, max = 4, desired = 2 }
    attendance   = { subnets = module.vpc.backend_subnet_ids, min = 2, max = 4, desired = 2 }
    salary       = { subnets = module.vpc.backend_subnet_ids, min = 2, max = 4, desired = 2 }
    notification = { subnets = module.vpc.backend_subnet_ids, min = 2, max = 4, desired = 2 }
  }
}

module "asg" {
  for_each              = local.asg_services
  source                = "../../modules/asg"
  name_prefix           = local.name_prefix
  service_name          = each.key
  subnet_ids            = each.value.subnets
  security_group_id     = module.security_groups.app_sg_ids[each.key]
  target_group_arn      = lookup(module.alb.target_group_arns, each.key, "")
  instance_profile_name = module.iam.instance_profile_name
  kms_key_arn           = module.kms.key_arn
  instance_type         = var.app_instance_type
  min_size              = each.value.min
  max_size              = each.value.max
  desired_capacity      = each.value.desired
  tags                  = local.common_tags
}

# 9. Data Tier VMs (Private A3/B3): PostgreSQL, Redis, ScyllaDB HA
module "postgres" {
  source                = "../../modules/data-vm"
  name_prefix           = local.name_prefix
  service_name          = "postgres"
  subnet_ids            = module.vpc.data_subnet_ids
  security_group_id     = module.security_groups.postgres_sg_id
  instance_profile_name = module.iam.instance_profile_name
  kms_key_arn           = module.kms.key_arn
  node_count            = 1
  instance_type         = var.data_vm_instance_type
  data_volume_gb        = 20
  tags                  = local.common_tags
}

module "redis" {
  source                = "../../modules/data-vm"
  name_prefix           = local.name_prefix
  service_name          = "redis"
  subnet_ids            = module.vpc.data_subnet_ids
  security_group_id     = module.security_groups.redis_sg_id
  instance_profile_name = module.iam.instance_profile_name
  kms_key_arn           = module.kms.key_arn
  node_count            = 1
  instance_type         = var.data_vm_instance_type
  tags                  = local.common_tags
}

module "scylladb" {
  source                = "../../modules/data-vm"
  name_prefix           = local.name_prefix
  service_name          = "scylladb"
  subnet_ids            = module.vpc.data_subnet_ids
  security_group_id     = module.security_groups.scylladb_sg_id
  instance_profile_name = module.iam.instance_profile_name
  kms_key_arn           = module.kms.key_arn
  node_count            = var.scylladb_node_count
  instance_type         = var.scylladb_instance_type
  data_volume_gb        = 50
  tags                  = local.common_tags
}

# 10. Supporting Services: AWS Backup & CloudWatch Monitoring
module "backup" {
  source      = "../../modules/backup"
  name_prefix = local.name_prefix
  kms_key_arn = module.kms.key_arn
  tags        = local.common_tags
}

module "monitoring" {
  source         = "../../modules/monitoring"
  name_prefix    = local.name_prefix
  kms_key_arn    = module.kms.key_arn
  alb_arn_suffix = module.alb.alb_arn_suffix
  tags           = local.common_tags
}

