variable "docker_host" {
  description = "Docker engine to talk to. CI sets TF_VAR_docker_host (catshop-cert)."
  type        = string
}

variable "port" {
  description = "The one host port this space was given. CI sets TF_VAR_port."
  type        = number
}

variable "bind_ip" {
  description = "Host address the port binds to. CI sets TF_VAR_bind_ip=127.0.0.1."
  type        = string
}

variable "edge_network" {
  description = "Name of the shared network the environments' proxies join."
  type        = string
  default     = "catshop-edge"
}

variable "environments" {
  description = "Path prefixes routed by the front door, one per environment."
  type        = list(string)
  default     = ["integration", "prod"]
}