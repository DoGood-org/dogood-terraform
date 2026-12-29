# api_hostname -> public ALB. The name stays fixed while the ALB DNS name changes on every
# recreate, so clients (frontend build, webhooks) never need the ALB name.
resource "cloudflare_dns_record" "api" {
  count = local.host_routing && local.dns_enabled ? 1 : 0

  zone_id = var.cloudflare_zone_id
  name    = var.api_hostname
  type    = "CNAME"
  content = module.alb["public"].dns_name
  ttl     = 1
  proxied = var.api_proxied
  comment = "${var.stage} API (terraform)"
}
