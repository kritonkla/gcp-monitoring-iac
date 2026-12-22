output "central_public_ip" {
  value = google_compute_instance.central.network_interface[0].access_config[0].nat_ip
}

output "central_internal_ip" {
  value = google_compute_instance.central.network_interface[0].network_ip
}

output "target_internal_ips" {
  value = { for k, v in google_compute_instance.targets : k => v.network_interface[0].network_ip }
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = <<-EOT
    [central]
    central-01 ansible_host=central-01 internal_ip=${google_compute_instance.central.network_interface[0].network_ip} public_ip=${google_compute_instance.central.network_interface[0].access_config[0].nat_ip}

    [targets]
    %{for k, v in google_compute_instance.targets~}
    ${k} ansible_host=${k} internal_ip=${v.network_interface[0].network_ip}
    %{endfor~}

    [all:vars]
    gcp_project=${var.project_id}
    gcp_zone=${var.zone}
    central_ip=${google_compute_instance.central.network_interface[0].network_ip}
    ansible_ssh_common_args='-o ProxyCommand="gcloud compute start-iap-tunnel %h %p --listen-on-stdin --project={{ gcp_project }} --zone={{ gcp_zone }} --verbosity=warning"'
  EOT
}
