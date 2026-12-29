# --- General ---

variable "stage" {
  description = "Stage name; must match the workspace"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-1"
}

variable "aws_profile" {
  description = "AWS CLI profile; null uses the default chain"
  type        = string
  default     = null
}

# --- Networking ---

variable "vpc_cidr_block" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "nat_instance_type" {
  description = "fck-nat instance type (internet egress for private subnets)"
  type        = string
  default     = "t4g.nano"
}

variable "nat_ami_id" {
  description = "Pinned fck-nat AMI (owner 568608671756) for aws_region and the nat_instance_type architecture; null: latest"
  type        = string
  default     = null

  validation {
    condition     = var.nat_ami_id == null || can(regex("^ami-[0-9a-f]+$", var.nat_ami_id))
    error_message = "nat_ami_id must look like ami-0123456789abcdef0."
  }
}

variable "nat_per_az" {
  description = "One fck-nat instance per AZ, each private route table through its own AZ; false: one instance in the first AZ"
  type        = bool
  default     = true
}

variable "app_egress_ports" {
  description = "TCP ports ECS tasks may reach on the internet (443; add 587/465 for SMTP)"
  type        = list(number)
  default     = [443]
}

# --- Database (RDS) ---

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_port" {
  description = "RDS port"
  type        = number
  default     = 5432
}

variable "db_multi_az" {
  description = "RDS Multi-AZ; false pins RDS to the first AZ"
  type        = bool
  default     = true
}

variable "db_read_replica_count" {
  description = "RDS read replicas"
  type        = number
  default     = 0
}

variable "db_deletion_protection" {
  description = "RDS deletion protection"
  type        = bool
  default     = true
}

variable "db_skip_final_snapshot" {
  description = "Skip the RDS final snapshot on delete"
  type        = bool
  default     = false
}

variable "db_apply_immediately" {
  description = "Apply RDS changes (version, class, ...) immediately; may cause downtime"
  type        = bool
  default     = false
}

variable "db_proxy_enabled" {
  description = "RDS Proxy in front of the primary; the app connects through it"
  type        = bool
  default     = false
}

# --- Compute (ECS Fargate) ---

variable "ecs_single_az" {
  description = "ECS tasks in the first AZ only"
  type        = bool
  default     = false
}

variable "ecs_task_cpu" {
  description = "Fargate task CPU units"
  type        = number
  default     = 256
}

variable "ecs_task_memory" {
  description = "Fargate task memory (MiB)"
  type        = number
  default     = 512
}

variable "ecs_min_capacity" {
  description = "Minimum ECS tasks"
  type        = number
  default     = 1
}

variable "ecs_max_capacity" {
  description = "Maximum ECS tasks"
  type        = number
  default     = 1
}

variable "ecs_autoscaling_target_cpu_utilization" {
  description = "Target average CPU (%) for ECS autoscaling"
  type        = number
  default     = 75

  validation {
    condition     = var.ecs_autoscaling_target_cpu_utilization > 0 && var.ecs_autoscaling_target_cpu_utilization <= 100
    error_message = "ecs_autoscaling_target_cpu_utilization must be between 1 and 100."
  }
}

variable "app_port" {
  description = "Backend port (PORT)"
  type        = number
  default     = 3000
}

variable "app_health_check_path" {
  description = "ALB health check path"
  type        = string
  default     = "/health/liveness"
}

variable "alb_public_enabled" {
  description = "Internet-facing ALB in the public subnets"
  type        = bool
  default     = true
}

variable "alb_internal_enabled" {
  description = "Internal ALB in the private subnets (VPC only)"
  type        = bool
  default     = false

  validation {
    condition     = var.alb_public_enabled || var.alb_internal_enabled
    error_message = "Enable at least one ALB (alb_public_enabled or alb_internal_enabled)."
  }
}

variable "api_hostname" {
  description = "Public API host (e.g. api.dogood.ink). Enables HTTPS (ACM) on the public ALB, 80 -> 443 redirect and host routing (other hosts get 404); null: plain HTTP"
  type        = string
  default     = null

  validation {
    condition     = var.api_hostname == null || var.alb_public_enabled
    error_message = "api_hostname needs alb_public_enabled = true."
  }
}

variable "api_proxied" {
  description = "Proxy api_hostname through Cloudflare (orange cloud); false: DNS only"
  type        = bool
  default     = true
}

# --- DNS (Cloudflare) ---

variable "cloudflare_api_token" {
  description = "Token with Zone:DNS:Edit on the zone; null: taken from CLOUDFLARE_API_TOKEN"
  type        = string
  sensitive   = true
  default     = null
}

variable "cloudflare_zone_id" {
  description = "Zone the stage's records are created in (API, ACM validation, frontend); null: no DNS records, they are only shown in outputs"
  type        = string
  default     = null
}

# --- Frontend (Amplify) ---

variable "amplify_app_id" {
  description = "Existing Amplify app (created in the console, not managed here); null: no frontend in this stage"
  type        = string
  default     = null

  validation {
    condition     = var.amplify_app_id == null || var.api_hostname != null
    error_message = "The frontend needs api_hostname (NEXT_PUBLIC_API_URL is built from it)."
  }
}

variable "frontend_branch" {
  description = "Git branch the stage deploys, e.g. develop"
  type        = string
  default     = null

  validation {
    condition     = var.amplify_app_id == null || var.frontend_branch != null
    error_message = "frontend_branch is required when amplify_app_id is set."
  }
}

variable "frontend_branch_stage" {
  description = "Amplify branch stage: PRODUCTION, BETA, DEVELOPMENT, EXPERIMENTAL or PULL_REQUEST"
  type        = string
  default     = "PRODUCTION"
}

variable "frontend_domain" {
  description = "Domain of the stage's Amplify domain association: <stage>.dogood.ink, or dogood.ink for prod"
  type        = string
  default     = null

  validation {
    condition     = var.amplify_app_id == null || var.frontend_domain != null
    error_message = "frontend_domain is required when amplify_app_id is set."
  }
}

variable "frontend_subdomains" {
  description = "Prefixes under frontend_domain served by the branch; \"\" is frontend_domain itself"
  type        = list(string)
  default     = [""]
}

variable "frontend_proxied" {
  description = "Proxy the frontend hostnames through Cloudflare (orange cloud); false: DNS only"
  type        = bool
  default     = true
}

variable "frontend_env" {
  description = "Branch environment variables; NEXT_PUBLIC_API_URL and BASE_URL are set from api_hostname and frontend_domain"
  type        = map(string)
  sensitive   = true
  default     = {}
}

variable "ecr_repository_name" {
  description = "Backend ECR repository, ending with -<stage>"
  type        = string
}

variable "backend_image_tag" {
  description = "Backend image tag in ecr_repository_name (CI tags images with the commit SHA)"
  type        = string
}

# --- Monitoring ---

variable "monitoring_enabled" {
  description = "Deploy the monitoring stack (Prometheus, Grafana, exporters on ECS EC2; access only through SSM), node_exporter on NAT and the ecs_exporter sidecar"
  type        = bool
  default     = false
}

variable "monitoring_instance_type" {
  description = "ECS container instance for the monitoring task"
  type        = string
  default     = "t4g.small"
}

variable "monitoring_volume_size" {
  description = "Root gp3 volume of the monitoring instance (GiB)"
  type        = number
  default     = 30
}

variable "prometheus_retention_time" {
  type    = string
  default = "15d"
}

variable "prometheus_retention_size" {
  description = "Prometheus TSDB size cap; keep well below monitoring_volume_size"
  type        = string
  default     = "15GB"
}

variable "backend_metrics_path" {
  description = "Backend app metrics path scraped on app_port; null: don't scrape the app"
  type        = string
  default     = "/metrics"
}

# --- Application ---

variable "app_secrets" {
  type      = map(string)
  sensitive = true
}

variable "app_secret_recovery_window_days" {
  description = "Recovery window for /dogood/<stage>/env; 0 deletes immediately"
  type        = number
  default     = 7
}

