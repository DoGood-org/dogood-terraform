variable "stage" {
  type = string
}

variable "app_id" {
  description = "Existing Amplify app, shared by all stages"
  type        = string
}

variable "branch_name" {
  description = "Git branch deployed by this stage"
  type        = string
}

variable "branch_stage" {
  description = "Amplify branch stage: PRODUCTION, BETA, DEVELOPMENT, EXPERIMENTAL or PULL_REQUEST"
  type        = string
  default     = "PRODUCTION"
}

variable "framework" {
  description = "Amplify branch framework; \"Next.js - SSR\" makes Amplify host the app as SSR compute"
  type        = string
  default     = "Next.js - SSR"
}

variable "environment_variables" {
  description = "Branch build/runtime variables"
  type        = map(string)
  sensitive   = true
}

variable "domain_name" {
  description = "Domain of this stage's domain association, e.g. develop.dogood.ink or dogood.ink"
  type        = string
}

variable "subdomains" {
  description = "Prefixes under domain_name served by the branch; \"\" is domain_name itself"
  type        = list(string)
  default     = [""]
}

variable "cloudflare_zone_id" {
  description = "Zone for the certificate and subdomain CNAMEs; null: no records (see outputs)"
  type        = string
  default     = null
}

variable "proxied" {
  description = "Proxy the frontend hostnames through Cloudflare"
  type        = bool
  default     = true
}

variable "aws_profile" {
  description = "Profile for the aws CLI call that starts a release"
  type        = string
}

variable "aws_region" {
  type = string
}
