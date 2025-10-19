output "secret_arns" {
  description = "Map of secret names to their ARNs"
  value = {
    for key, secret in aws_secretsmanager_secret.this : key => secret.arn
  }
}

output "secret_ids" {
  description = "Map of secret names to their IDs"
  value = {
    for key, secret in aws_secretsmanager_secret.this : key => secret.id
  }
}

