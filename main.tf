terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

provider "yandex" {
  token     = var.yc_token  # Или используй переменные окружения
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = "ru-central1-b"
}

resource "yandex_vpc_network" "monitoring_net" {
  name = "monitoring-network"
}

resource "yandex_vpc_subnet" "monitoring_subnet" {
  name           = "monitoring-subnet"
  zone           = "ru-central1-b"
  network_id     = yandex_vpc_network.monitoring_net.id
  v4_cidr_blocks = ["10.129.0.0/24"]
}

# Security group для мониторинга
resource "yandex_vpc_security_group" "monitoring_sg" {
  name       = "monitoring-security-group"
  network_id = yandex_vpc_network.monitoring_net.id

  # Разрешить SSH для управления (опционально ограничи CIDR, например, на свой IP)
  ingress {
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]  # Замени на конкретный IP для безопасности
  }

  # Разрешить доступ к Prometheus
  ingress {
    protocol       = "TCP"
    port           = 9090
    v4_cidr_blocks = ["0.0.0.0/0"]  # Или ограничи для Grafana VM
  }

  # Разрешить доступ к Grafana
  ingress {
    protocol       = "TCP"
    port           = 3000
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # Опционально: egress для исходящего трафика (если нужно)
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# VM для Prometheus (обновлено с security group)
resource "yandex_compute_instance" "prometheus" {
  name        = "prometheus-vm"
  platform_id = "standard-v1"
  zone        = "ru-central1-b"

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = var.image_id 
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.monitoring_subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.monitoring_sg.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }
}

# VM для Grafana (обновлено аналогично)
resource "yandex_compute_instance" "grafana" {
  name        = "grafana-vm"
  platform_id = "standard-v1"
  zone        = "ru-central1-b"

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = var.image_id
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.monitoring_subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.monitoring_sg.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }
}

