variable "docker_host" {
  description = "Docker daemon the provider talks to. CI sets TF_VAR_docker_host."
  type        = string
  # no default: a default that only works on your laptop breaks in CI
}

variable "port" {
  description = "Host port the proxy publishes. Given by the workflow."
  type        = number
}

variable "bind_ip" {
  description = "Host IP the proxy binds to. Given by the workflow."
  type        = string
}

variable "public_url" {
  description = "Public URL the course proxy serves this stack at. CI sets TF_VAR_public_url."
  type        = string
  # Display value only, unlike docker_host: an empty default keeps a local
  # plan working, and outputs.tf falls back to bind_ip:port.
  default = ""
}

variable "web_replicas" {
  description = "How many web copies sit behind the proxy."
  type        = number
  default     = 2
}