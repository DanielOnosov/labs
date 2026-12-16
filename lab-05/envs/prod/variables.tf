variable "docker_host" {
  description = "CI sets TF_VAR_docker_host (catshop-cert)."
  type        = string
}

variable "image" {
  description = "Image repository, no tag. CI sets TF_VAR_image."
  type        = string
}

variable "image_digest" {
  description = "sha256:... resolved once by the pipeline. CI sets TF_VAR_image_digest."
  type        = string
}

variable "edge_network" {
  description = "The network lab-05/edge created."
  type        = string
  default     = "catshop-edge"
}

variable "db_password" {
  description = "Environment secret DB_PASSWORD."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "Environment secret APP_SECRET."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "Environment variable CAT_GREETING."
  type        = string
}