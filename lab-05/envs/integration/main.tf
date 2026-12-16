terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }

  backend "http" {
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

provider "docker" {
  host = var.docker_host
}

module "stack" {
  source = "../../modules/stack"

  env_name     = "integration"
  image        = var.image
  image_digest = var.image_digest
  edge_network = var.edge_network

  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting

  log_level     = "debug"
  cats_per_page = 2
}