locals {
  # App services and their ALB-facing ports (per SG matrix)
  app_services = {
    frontend     = 3000
    employee     = 8080
    attendance   = 8081
    salary       = 8082
    notification = 8085
  }
}

# 1. ALB Security Group (HTTP 80 + HTTPS 443 from internet)
resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb-sg"
  description = "Allow HTTP and HTTPS traffic to ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-alb-sg" })
}

# 2. Frontend & Backend Service Security Groups (only reachable from ALB; managed via SSM)
resource "aws_security_group" "app" {
  for_each    = local.app_services
  name        = "${var.name_prefix}-${each.key}-sg"
  description = "Allow traffic on port ${each.value} from ALB only"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Traffic from ALB"
    from_port       = each.value
    to_port         = each.value
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-${each.key}-sg" })
}

# 3. PostgreSQL RDS Security Group (5432 from attendance-sg only)
resource "aws_security_group" "postgres" {
  name        = "${var.name_prefix}-postgres-sg"
  description = "Allow PostgreSQL from Attendance API only"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL from Attendance API"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app["attendance"].id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-postgres-sg" })
}

# 4. ElastiCache Redis Security Group (6379 from employee, attendance, salary)
resource "aws_security_group" "redis" {
  name        = "${var.name_prefix}-redis-sg"
  description = "Allow Redis from Employee, Attendance, and Salary APIs"
  vpc_id      = var.vpc_id

  ingress {
    description = "Redis from Employee, Attendance, and Salary APIs"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    security_groups = [
      aws_security_group.app["employee"].id,
      aws_security_group.app["attendance"].id,
      aws_security_group.app["salary"].id,
    ]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-redis-sg" })
}

# 5. ScyllaDB HA Security Group (9042 from employee & salary + 7000-7001 intra-cluster gossip)
resource "aws_security_group" "scylladb" {
  name        = "${var.name_prefix}-scylladb-sg"
  description = "Allow ScyllaDB CQL from Employee & Salary APIs + intra-cluster gossip"
  vpc_id      = var.vpc_id

  ingress {
    description = "CQL from Employee and Salary APIs"
    from_port   = 9042
    to_port     = 9042
    protocol    = "tcp"
    security_groups = [
      aws_security_group.app["employee"].id,
      aws_security_group.app["salary"].id,
    ]
  }

  ingress {
    description = "ScyllaDB intra-cluster gossip and replication"
    from_port   = 7000
    to_port     = 7001
    protocol    = "tcp"
    self        = true
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-scylladb-sg" })
}

