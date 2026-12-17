output "copies" {
  description = "The application containers behind this environment's proxy."
  value       = docker_container.app[*].name
}