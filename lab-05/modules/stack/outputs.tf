output "copies" {
  description = "The application containers behind this environment's proxy."
  value       = docker_container.app[*].name
}
output "config_hash" {
  description = "What /ready will report as `config`, known at plan time."
  # Derived from two sensitive inputs, so Terraform refuses to show it unless
  # told otherwise. Only truncated sha256 fingerprints of them are in it, and
  # app.py serves the same value to anyone on /ready.
  value = nonsensitive(local.config_hash)
}
