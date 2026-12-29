# ACM certificate for the public ALB (api_hostname), validated by DNS records in Cloudflare:
# created here when cloudflare_zone_id is set, otherwise added by hand (acm_validation_records
# output). ACM reuses the same validation CNAME for a name in this account.
locals {
  https_enabled = var.public_alb_enabled && length(var.tls_hostnames) > 0
  host_routing  = local.https_enabled && var.api_hostname != null
  dns_enabled   = var.cloudflare_zone_id != null
}

resource "aws_acm_certificate" "this" {
  count = local.https_enabled ? 1 : 0

  domain_name               = var.tls_hostnames[0]
  subject_alternative_names = slice(var.tls_hostnames, 1, length(var.tls_hostnames))
  validation_method         = "DNS"

  tags = {
    Name    = "${var.stage}-alb-certificate"
    Service = "backend"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# One record per name; for_each keys come from tls_hostnames, so they are known at plan
resource "cloudflare_dns_record" "acm_validation" {
  for_each = local.https_enabled && local.dns_enabled ? toset(var.tls_hostnames) : toset([])

  zone_id = var.cloudflare_zone_id
  name = trimsuffix(one([
    for o in aws_acm_certificate.this[0].domain_validation_options : o.resource_record_name if o.domain_name == each.key
  ]), ".")
  type = "CNAME"
  content = trimsuffix(one([
    for o in aws_acm_certificate.this[0].domain_validation_options : o.resource_record_value if o.domain_name == each.key
  ]), ".")
  ttl     = 1
  proxied = false
  comment = "ACM validation, ${var.stage} ALB (terraform)"
}

# Waits (up to 75 min) until the validation CNAMEs exist and the certificate is issued
resource "aws_acm_certificate_validation" "this" {
  count = local.https_enabled ? 1 : 0

  certificate_arn = aws_acm_certificate.this[0].arn

  depends_on = [cloudflare_dns_record.acm_validation]
}
