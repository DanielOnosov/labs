variable "env_name" {
  description = "integration or prod. Prefixes every container, network and volume."
  type        = string
}

variable "image" {
  description = "Image repository without tag, e.g. ghcr.io/<owner>/catshop."
  type        = string
}

variable "image_digest" {
  description = "The digest resolved once by the pipeline. A tag is not accepted."
  type        = string

  validation {
    condition     = can(regex("^sha256:[0-9a-f]{64}$", var.image_digest))
    error_message = "image_digest must be a full sha256:<64 hex> digest, not a tag."
  }
}

variable "replicas" {
  description = "How many copies of the application run behind the proxy."
  type        = number
  default     = 2
}

variable "edge_network" {
  description = "The front door's network (created by lab-05/edge). The proxy joins it."
  type        = string
}

variable "db_password" {
  description = "Postgres password. From the environment secret DB_PASSWORD."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "From the environment secret APP_SECRET."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "From the environment variable CAT_GREETING."
  type        = string
}

variable "log_level" {
  description = "Ordinary per-environment setting."
  type        = string
  default     = "info"
}

variable "cats_per_page" {
  description = "Ordinary per-environment setting."
  type        = number
  default     = 3
}