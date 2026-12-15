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
}

variable "web_replicas" {
  description = "How many web copies sit behind the proxy."
  type        = number
  default     = 2
}