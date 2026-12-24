terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/dockerDesktopLinuxEngine"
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

  # Page de statut lue par l'exporteur (port non publié sur Windows)
  upload {
    file    = "/etc/nginx/conf.d/status.conf"
    content = <<-EOT
      server {
        listen 8081;
        location /stub_status {
          stub_status;
        }
      }
    EOT
  }
}

resource "docker_image" "exporter" {
  name = "nginx/nginx-prometheus-exporter:latest"
}

resource "docker_container" "exporter" {
  name    = "nginx-exporter"
  image   = docker_image.exporter.image_id
  command = ["--nginx.scrape-uri=http://serveur-web:8081/stub_status"]

  networks_advanced {
    name = docker_network.labo.name
  }

  ports {
    internal = 9113
    external = 9113
  }

  depends_on = [docker_container.web]
}

resource "docker_image" "prometheus" {
  name = "prom/prometheus:latest"
}

resource "docker_container" "prometheus" {
  name  = "prometheus"
  image = docker_image.prometheus.image_id

  networks_advanced {
    name = docker_network.labo.name
  }

  ports {
    internal = 9090
    external = 9090
  }

  upload {
    file    = "/etc/prometheus/prometheus.yml"
    content = <<-EOT
      global:
        scrape_interval: 15s
      scrape_configs:
        - job_name: nginx
          static_configs:
            - targets: ["nginx-exporter:9113"]
    EOT
  }
}
resource "docker_image" "grafana" {
  name = "grafana/grafana:latest"
}

resource "docker_volume" "grafana" {
  name = "grafana-data"
}

resource "docker_container" "grafana" {
  name  = "grafana"
  image = docker_image.grafana.image_id

  networks_advanced {
    name = docker_network.labo.name
  }

  ports {
    internal = 3000
    external = 3000
  }

  volumes {
    volume_name    = docker_volume.grafana.name
    container_path = "/var/lib/grafana"
  }

  upload {
    file    = "/etc/grafana/provisioning/datasources/prometheus.yml"
    content = <<-EOT
      apiVersion: 1
      datasources:
        - name: Prometheus
          type: prometheus
          access: proxy
          url: http://prometheus:9090
          isDefault: true
    EOT
  }
}