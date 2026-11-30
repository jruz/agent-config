variable "tag" {
  type = string
}

variable "name" {
  type = string
}

variable "domain" {
  type = string
}

variable "REVISION" {
  type = string
}

job "REPO_NAME" {
  datacenters = ["ovh-gra"]
  type        = "service"

  group "app" {
    count = 1

    ephemeral_disk {
      size = 50
    }

    network {
      mode = "bridge"
      port "http" {
        to = 3000
      }
    }

    service {
      name     = var.name
      port     = "http"
      provider = "nomad"
      tags = [
        "traefik.enable=true",
        "traefik.http.routers.${var.name}.rule=Host(`${var.domain}`)",
        "traefik.http.routers.${var.name}.entrypoints=websecure",
        "traefik.http.routers.${var.name}.tls.certresolver=le",
      ]

      check {
        type     = "http"
        path     = "/revision"
        interval = "10s"
        timeout  = "5s"
      }
    }

    task "app" {
      driver = "docker"

      logs {
        max_files     = 2
        max_file_size = 10
      }

      config {
        image = "registry.jruz.io/jruz/REPO_NAME:${var.tag}"
      }

      env {
        REVISION = var.REVISION
      }

      resources {
        cpu    = 100
        memory = 256
      }
    }
  }
}
