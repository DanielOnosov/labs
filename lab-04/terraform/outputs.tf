output "url" {
  # The pipeline probes this from the runner, so in CI it must be the public address
  # (the proxy itself listens on loopback, unreachable from outside the server).
  # Locally public_url is unset, so fall back to the proxy's own bind address.
  description = "Public URL of the stack."
  value       = var.public_url != "" ? trimsuffix(var.public_url, "/") : "http://${var.bind_ip}:${var.port}"
}
