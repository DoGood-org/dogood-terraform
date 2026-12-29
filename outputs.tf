output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}


output "db_endpoint" {
  value = module.database.db_endpoint
}

output "db_proxy_endpoint" {
  value = module.database.db_proxy_endpoint
}

output "ecs_cluster_arn" {
  value = module.backend.cluster_arn
}

output "ecs_service_name" {
  value = module.backend.service_name
}

output "load_balancer_dns_name" {
  value = module.backend.load_balancer_dns_name
}

output "internal_load_balancer_dns_name" {
  value = module.backend.internal_load_balancer_dns_name
}

output "acm_validation_records" {
  description = "Without cloudflare_zone_id: add in Cloudflare as DNS only (grey cloud); the first apply waits until the certificate is issued"
  value       = var.cloudflare_zone_id == null ? module.backend.acm_validation_records : {}
}

output "dns_records" {
  description = "Without cloudflare_zone_id: CNAMEs to create in Cloudflare for the public ALB"
  value = var.api_hostname == null || var.cloudflare_zone_id != null ? {} : {
    (var.api_hostname) = { type = "CNAME", value = module.backend.load_balancer_dns_name, proxy = "proxied or DNS only (SSL mode Full (strict) when proxied)" }
  }
}

output "frontend_urls" {
  value = one(module.frontend[*].urls)
}

output "frontend_dns_records" {
  description = "Without cloudflare_zone_id: CNAMEs to create in Cloudflare for the frontend (certificate one DNS only)"
  value       = one(module.frontend[*].dns_records)
}

output "monitoring_cluster_name" {
  value = one(module.monitoring[*].cluster_name)
}

output "monitoring_service_name" {
  value = one(module.monitoring[*].service_name)
}

output "grafana_admin_secret_arn" {
  value = one(module.monitoring[*].admin_secret_arn)
}
