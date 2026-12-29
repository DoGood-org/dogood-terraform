# The Amplify app (GitHub connection, build spec, service role) and its branch are created in
# the console: the branch is a placeholder that must always exist. A stage adopts the branch
# (imports.tf in the root module) and adds its own domain and DNS records.
locals {
  dns_enabled = var.cloudflare_zone_id != null

  # "<prefix> CNAME <target>" / " CNAME <target>" for the domain itself
  subdomain_targets = {
    for sd in aws_amplify_domain_association.this.sub_domain :
    sd.prefix => element(split(" ", trimspace(sd.dns_record)), length(split(" ", trimspace(sd.dns_record))) - 1)
  }

  # "_x.<domain>. CNAME _y.acm-validations.aws."
  certificate_record = split(" ", trimspace(aws_amplify_domain_association.this.certificate_verification_dns_record))
}

resource "aws_amplify_branch" "this" {
  app_id            = var.app_id
  branch_name       = var.branch_name
  stage             = var.branch_stage
  framework         = var.framework
  enable_auto_build = true

  # Branch variables override the app-level ones ("All branches" in the console)
  environment_variables = var.environment_variables

  tags = {
    Name    = "${var.stage}-frontend"
    Service = "frontend"
  }

  # Adopted from the console; deleting it also drops the domains mapped to it (dogood.ink).
  # Destroying a stage needs `terraform state rm` of this branch first.
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_amplify_domain_association" "this" {
  app_id                 = var.app_id
  domain_name            = var.domain_name
  enable_auto_sub_domain = false

  # The records below are created from this resource's attributes, so it can't wait for them
  wait_for_verification = false

  certificate_settings {
    type = "AMPLIFY_MANAGED"
  }

  dynamic "sub_domain" {
    for_each = toset(var.subdomains)

    content {
      branch_name = aws_amplify_branch.this.branch_name
      prefix      = sub_domain.value
    }
  }
}

resource "cloudflare_dns_record" "certificate" {
  count = local.dns_enabled ? 1 : 0

  zone_id = var.cloudflare_zone_id
  name    = trimsuffix(local.certificate_record[0], ".")
  type    = "CNAME"
  content = trimsuffix(local.certificate_record[2], ".")
  ttl     = 1
  proxied = false
  comment = "Amplify certificate validation, ${var.stage} frontend (terraform)"
}

resource "cloudflare_dns_record" "subdomain" {
  for_each = local.dns_enabled ? toset(var.subdomains) : toset([])

  zone_id = var.cloudflare_zone_id
  name    = each.key == "" ? var.domain_name : "${each.key}.${var.domain_name}"
  type    = "CNAME"
  content = local.subdomain_targets[each.key]
  ttl     = 1
  proxied = var.proxied
  comment = "${var.stage} frontend (terraform)"
}

# NEXT_PUBLIC_* are baked in at build time and creating a branch doesn't build it:
# start a release whenever the branch is (re)created or its variables change.
resource "terraform_data" "release" {
  triggers_replace = [
    aws_amplify_branch.this.arn,
    sha256(jsonencode(var.environment_variables)),
  ]

  provisioner "local-exec" {
    command = "aws amplify start-job --app-id '${var.app_id}' --branch-name '${aws_amplify_branch.this.branch_name}' --job-type RELEASE --query jobSummary.jobId --output text"

    environment = {
      AWS_PROFILE = var.aws_profile
      AWS_REGION  = var.aws_region
    }
  }
}
