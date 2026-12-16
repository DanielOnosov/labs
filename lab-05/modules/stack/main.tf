locals {
  database_url = "postgresql://catshop:${var.db_password}@${var.env_name}-db:5432/catshop"
}

# ---------------------------------------------------------------- private network
# Only this environment's containers are on it, so prod's app cannot even
# resolve integration-db: Docker DNS answers only on shared networks.
resource "docker_network" "env" {
  name = "${var.env_name}-net"
}

resource "docker_volume" "pgdata" {
  name = "${var.env_name}-pgdata"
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

# Pulled BY DIGEST: the same bytes integration ran.
resource "docker_image" "app" {
  name         = "${var.image}@${var.image_digest}"
  keep_locally = true # the other environment may still be running it
}

# ---------------------------------------------------------------- database
resource "docker_container" "db" {
  name    = "${var.env_name}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=catshop",
  ]

  networks_advanced {
    name = docker_network.env.id
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }
}

# ---------------------------------------------------------------- app copies (ONE resource)
resource "docker_container" "app" {
  count    = var.replicas
  name     = "${var.env_name}-app-${count.index}"
  hostname = "${var.env_name}-app-${count.index}"
  image    = docker_image.app.image_id
  restart  = "unless-stopped"

  env = [
    "APP_ENV=${var.env_name}",
    "INSTANCE_ID=${var.env_name}-app-${count.index}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=${local.database_url}",
    "IMAGE_DIGEST=${var.image_digest}",
  ]

  networks_advanced {
    name = docker_network.env.id
  }

  depends_on = [docker_container.db]
}

# ---------------------------------------------------------------- proxy
# On two networks: its own (to reach the apps) and the edge network (so the
# front door can reach it as <env>-proxy). No ports block: only edge publishes.
resource "docker_container" "proxy" {
  name    = "${var.env_name}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.env.id
  }

  networks_advanced {
    name = var.edge_network
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/proxy.conf.tftpl", {
      backends = docker_container.app[*].name
      # The app ids are in the file so that new app containers (a new digest)
      # also replace the proxy: nginx resolves upstream names only at startup.
      generation = join(",", docker_container.app[*].id)
    })
  }
}