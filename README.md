# OTMS One-Click AWS Infrastructure & CI/CD

Automated, production-standard **One-Click Infrastructure & Deployment** for **OTMS (OT-MICROSERVICES)** on **AWS Mumbai (`ap-south-1`)** using:
- **Terraform Modules** (`>= 1.10.0` with **S3 Native State Locking** — no DynamoDB required)
- **Ansible** (**No Docker**, native runtimes + `systemd`, **AWS SSM + `aws_ec2` Dynamic Inventory** — no public SSH/Bastion required)
- **Jenkins (`192.168.8.210`)** using **Job DSL** + **Shared Library**

---

## Architecture Highlights
- **Region & Network**: `ap-south-1` (`ap-south-1a` & `ap-south-1b`), `10.0.0.0/16` VPC with Public, Private Frontend (`A1/B1`), Private Backend (`A2/B2`), and Private Data (`A3/B3`) subnets.
- **Edge**: Route 53 → AWS WAF → Multi-AZ Application Load Balancer (`80`/`443`).
- **Services (No Docker, `systemd`)**:
  - `frontend` (React / Node 16 / `serve` on `:3000`) → `/`
  - `employee` (Go 1.20 + Nginx rewrite on `:8080`) → `/employee/*`
  - `attendance` (Python 3.11 / Gunicorn + Nginx rewrite on `:8081`) → `/attendance/*`
  - `salary` (Java 17 Spring Boot on `:8082`) → `/salary/*`
  - `notification` (Python background scheduler, `EC2` ASG health check)
- **Data Tier VMs (Private A3/B3, EC2 + Ansible)**: PostgreSQL (`5432`), Redis (`6379`), ScyllaDB HA Cluster (`9042`).
- **Supporting**: AWS KMS, AWS Backup (daily snapshots), CloudWatch Logs & Alarms, AWS Systems Manager (SSM).

---

## Quickstart (One-Click Setup)

### 1. One-Time Bootstrap (Terraform State & SSM S3 Buckets)
```bash
cd terraform/bootstrap
terraform init
terraform apply
```
Note the outputs: `tf_state_bucket_name` and `ansible_ssm_bucket_name`.

### 2. Jenkins Server (`192.168.8.210`) Prerequisites
Install on the Jenkins agent:
- `terraform` (`>= 1.10.0`)
- `ansible` + `awscli` + `session-manager-plugin` + `jq`
- Jenkins plugins: **AWS Credentials**, **Job DSL**, **Pipeline Utility Steps**
- Add AWS IAM credentials in Jenkins with ID `aws-otms-creds`
- Register Shared Library `otms-shared-library` pointing to `jenkins/shared-library` in this repo

### 3. Run Seed Job (Job DSL)
Create one **Freestyle Seed Job** in Jenkins pointing to `jenkins/dsl/seed_jobs.groovy` (**Process Job DSLs**). Running it creates:
- `Kubeclan_All_Sprint_Demo/otms-dev-one-click`
- `Kubeclan_All_Sprint_Demo/otms-staging-one-click`
- `Kubeclan_All_Sprint_Demo/otms-prod-one-click`

### 4. One-Click Deploy!
Open `Kubeclan_All_Sprint_Demo/otms-dev-one-click` → **Build with Parameters** → `ACTION=apply` → **Build**.
To tear down everything cleanly, run with `ACTION=destroy`.

