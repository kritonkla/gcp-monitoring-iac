# Enable OS Login across the project
resource "google_compute_project_metadata_item" "os_login" {
  key   = "enable-oslogin"
  value = "TRUE"
}

# Project-wide read & IAP SSH roles for teammates
locals {
  project_roles = [
    "roles/compute.viewer",
    "roles/iap.tunnelResourceAccessor",
    "roles/compute.osAdminLogin",
    "roles/iam.serviceAccountUser"
  ]

  teammate_project_bindings = flatten([
    for email in var.teammate_emails : [
      for role in local.project_roles : {
        email = email
        role  = role
      }
    ]
  ])

  managed_targets = toset(["target-02", "target-03"])

  teammate_instance_bindings = flatten([
    for email in var.teammate_emails : [
      for inst in local.managed_targets : {
        email    = email
        instance = inst
      }
    ]
  ])
}

resource "google_project_iam_member" "teammate_project_access" {
  for_each = { for b in local.teammate_project_bindings : "${b.email}-${b.role}" => b }
  project  = var.project_id
  role     = each.value.role
  member   = "user:${each.value.email}"
}

# Instance-level Admin strictly on target-02 and target-03
resource "google_compute_instance_iam_member" "teammate_target_admin" {
  for_each      = { for b in local.teammate_instance_bindings : "${b.email}-${b.instance}" => b }
  project       = var.project_id
  zone          = var.zone
  instance_name = google_compute_instance.targets[each.value.instance].name
  role          = "roles/compute.instanceAdmin.v1"
  member        = "user:${each.value.email}"
}
