output "url" {
  # The pipeline probes this from the runner, so it must be the public address
  # (the proxy itself listens on loopback, unreachable from outside the server).
  description = "Public URL of the stack."
  value       = trimsuffix(var.public_url, "/")
}