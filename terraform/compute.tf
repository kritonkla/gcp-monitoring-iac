data "google_compute_image" "ubuntu_2404" {
  family  = "ubuntu-2404-lts-amd64"
  project = "ubuntu-os-cloud"
}

resource "google_compute_instance" "central" {
  name         = "central-01"
  machine_type = "e2-medium"
  zone         = var.zone
  tags         = ["central-server"]

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu_2404.self_link
      size  = 20
      type  = "pd-balanced"
    }
  }

  network_interface {
    network = "default"
    access_config {} # Ephemeral public IP for sslip.io / HTTPS
  }
}

resource "google_compute_instance" "targets" {
  for_each     = var.target_nodes
  name         = each.key
  machine_type = "e2-micro"
  zone         = var.zone
  tags         = ["monitored-vm"]

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu_2404.self_link
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config {} # Needed for apt updates & outbound traffic
  }
}
