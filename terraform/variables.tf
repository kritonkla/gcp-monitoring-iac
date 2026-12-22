variable "project_id" {
  description = "Your GCP Project ID"
  type        = string
}

variable "region" {
  type    = string
  default = "asia-southeast1"
}

variable "zone" {
  type    = string
  default = "asia-southeast1-b"
}

variable "target_nodes" {
  description = "List of monitored target VMs"
  type        = set(string)
  default     = ["target-01", "target-02", "target-03"]
}

variable "teammate_emails" {
  description = "Teammate Google emails (without 'user:' prefix)"
  type        = set(string)
  default     = []
}
