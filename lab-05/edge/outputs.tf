output "network" {
  description = "The shared network; each environment's proxy joins it by this name."
  value       = docker_network.edge.name
}
