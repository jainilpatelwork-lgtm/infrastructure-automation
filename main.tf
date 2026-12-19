terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

variable "docker_host" {
  type    = string
  default = "unix:///run/user/1000/podman/podman.sock"
}

variable "public_key_path" {
  type    = string
  default = "~/.ssh/infra_demo.pub"
}

provider "docker" {
  host = var.docker_host
}

locals {
  servers = {
    web1 = { ssh_port = 2221, http_port = 8081 }
    web2 = { ssh_port = 2222, http_port = 8082 }
  }
}

resource "docker_image" "server" {
  name         = "infra-server:latest"
  keep_locally = true
  build {
    context = "${path.module}/server"
  }
}

resource "docker_network" "lab" {
  name = "infra-lab"
}

resource "docker_container" "server" {
  for_each = local.servers

  name     = each.key
  hostname = each.key
  image    = docker_image.server.image_id

  networks_advanced {
    name = docker_network.lab.name
  }

  ports {
    internal = 22
    external = each.value.ssh_port
    ip       = "127.0.0.1"
  }

  ports {
    internal = 80
    external = each.value.http_port
    ip       = "127.0.0.1"
  }

  upload {
    file    = "/root/.ssh/authorized_keys"
    content = file(pathexpand(var.public_key_path))
  }
}

output "servers" {
  value = { for name, s in local.servers : name => "ssh -i ~/.ssh/infra_demo -p ${s.ssh_port} root@127.0.0.1" }
}
