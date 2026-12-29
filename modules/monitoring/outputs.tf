output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "service_name" {
  value = module.service.name
}

output "admin_secret_arn" {
  value = aws_secretsmanager_secret.grafana.arn
}
