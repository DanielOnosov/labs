output "url" {
  description = "Where the proxy listens on the server."
  value       = "http://${var.bind_ip}:${var.port}/"
}