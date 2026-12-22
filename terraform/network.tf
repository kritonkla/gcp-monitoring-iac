# 1. SSH strictly via GCP Identity-Aware Proxy (IAP)
resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "allow-iap-ssh"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["monitored-vm", "central-server"]
}

# 2. Public HTTP/HTTPS strictly for central-01 (NGINX Reverse Proxy)
resource "google_compute_firewall" "allow_central_https" {
  name    = "allow-central-https"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["central-server"]
}

# 3. Internal VPC traffic for Loki (3100) and Zabbix (10050, 10051)
resource "google_compute_firewall" "allow_internal_monitoring" {
  name    = "allow-internal-monitoring"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["3100", "10050", "10051"]
  }

  source_ranges = ["10.148.0.0/20"]
  target_tags   = ["monitored-vm", "central-server"]
}
