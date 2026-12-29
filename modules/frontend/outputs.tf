output "urls" {
  value = [for p in var.subdomains : "https://${p == "" ? "" : "${p}."}${var.domain_name}"]
}

output "dns_records" {
  description = "CNAMEs for Cloudflare when cloudflare_zone_id is null; the certificate one must be DNS only"
  value = local.dns_enabled ? {} : merge(
    { (trimsuffix(local.certificate_record[0], ".")) = trimsuffix(local.certificate_record[2], ".") },
    { for p, target in local.subdomain_targets : (p == "" ? var.domain_name : "${p}.${var.domain_name}") => target },
  )
}
