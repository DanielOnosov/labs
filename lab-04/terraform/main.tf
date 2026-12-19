terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0" # pinned; never leave version out
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# ---------------------------------------------------------------- images
resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# ---------------------------------------------------------------- network + volume
resource "docker_network" "net" {
  name = "catshop-net"
}

resource "docker_volume" "pgdata" {
  name = "catshop-pgdata"
}

# ---------------------------------------------------------------- database
resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_container" "db" {
  name  = "db"
  image = docker_image.postgres.image_id

  # The password goes in as a file, not an env var, so `docker inspect db`
  # does not print it. (It is still in the Terraform state in plain text.)
  env = [
    "POSTGRES_PASSWORD_FILE=/run/secrets/db_password",
    "POSTGRES_DB=catshop",
  ]

  upload {
    file    = "/run/secrets/db_password"
    content = random_password.db.result
  }

  networks_advanced {
    name = docker_network.net.id
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  # NO ports block, on purpose
}

# ---------------------------------------------------------------- web copies (ONE resource, count)
resource "docker_container" "web" {
  count    = var.web_replicas
  name     = "web-${count.index}"
  hostname = "web-${count.index}" # this is what /whoami returns
  image    = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.net.id
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = file("${path.module}/web.conf")
  }
}

# ---------------------------------------------------------------- proxy (the ONLY ports block)
resource "docker_container" "proxy" {
  name  = "proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.net.id
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.web[*].name # this reference also orders proxy after web
    })
  }
}