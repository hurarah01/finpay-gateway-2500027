terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_volume" "finpay_vol" {
  name = "finpay-vol-2500027"
}

resource "docker_image" "nginx_alpine" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_container" "finpay_service" {
  name    = "finpay-service-2500027"
  image   = docker_image.nginx_alpine.image_id
  restart = "unless-stopped"

  ports {
    internal = 80
    external = 8086
  }

  volumes {
    volume_name    = docker_volume.finpay_vol.name
    container_path = "/etc/nginx/conf.d/finpay"
    read_only      = false
  }
}
