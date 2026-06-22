terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "devops_network" {
  name = "terraform-devops-network"
}

resource "docker_image" "nginx" {
  name = "nginx:latest"
}

resource "docker_image" "prometheus" {
  name = "prom/prometheus:latest"
}

resource "docker_image" "grafana" {
  name = "grafana/grafana:latest"
}

resource "docker_container" "nginx" {
  name  = "terraform-nginx"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = var.nginx_port
  }

  networks_advanced {
    name = docker_network.devops_network.name
  }
}

resource "docker_container" "prometheus" {
  name  = "terraform-prometheus"
  image = docker_image.prometheus.image_id

  ports {
    internal = 9090
    external = var.prometheus_port
  }

  networks_advanced {
    name = docker_network.devops_network.name
  }
}

resource "docker_container" "grafana" {
  name  = "terraform-grafana"
  image = docker_image.grafana.image_id

  ports {
    internal = 3000
    external = var.grafana_port
  }

  networks_advanced {
    name = docker_network.devops_network.name
  }
}

output "nginx_url" {
  value = "http://localhost:8085"
}

output "prometheus_url" {
  value = "http://localhost:9095"
}

output "grafana_url" {
  value = "http://localhost:3005"
}
