terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/docker_engine"
}

resource "docker_network" "labo" {
  name = "reseau-labo"
}

resource "docker_image" "nginx" {
  name = "nginx:latest"
}

resource "docker_container" "web" {
  name  = "serveur-web"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.labo.name
  }

  ports {
    internal = 80
    external = 8080
  }
}