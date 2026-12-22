# GCP Monitoring Stack — Infrastructure as Code (Terraform + Ansible)

Automated provisioning and configuration for a 4-VM open-source monitoring and log centralization stack on Google Cloud Platform (`asia-southeast1-b`):
- **`central-01` (`e2-medium`)**: Zabbix 7.4 Server + PostgreSQL, Grafana OSS (with Alexander Zobnin Zabbix plugin), Grafana Loki (persistent `/var/lib/loki`, `log_level: warn`, `rsyslog` spam filter), NGINX.
- **`target-01`, `target-02`, `target-03` (`e2-micro`)**: NGINX web server, Zabbix 7.4 Agent 2, Grafana Alloy.
- **Security**: SSH locked down strictly to GCP Identity-Aware Proxy (IAP `35.235.240.0/20`), project-level OS Login, and granular IAM bindings.

## Prerequisites
1. Install **Terraform** (`>= 1.5.0`), **Ansible**, and the **Google Cloud SDK (`gcloud`)**.
2. Authenticate with GCP:
   ```bash
   gcloud auth login
   gcloud auth application-default login
   ```
3. Register your SSH key with GCP OS Login and note your POSIX username:
   ```bash
   gcloud compute os-login ssh-keys add --key-file=~/.ssh/google_compute_engine.pub
   gcloud compute os-login describe-profile --format="value(posixAccounts[0].username)"
   ```
4. Install the Ansible PostgreSQL collection:
   ```bash
   ansible-galaxy collection install community.postgresql
   ```

## Quick Start

### 1. Provision GCP Infrastructure (Terraform)
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your GCP project_id and teammate emails

terraform init
terraform plan
terraform apply
```
Terraform will automatically generate `../ansible/inventory.ini` with the VM IPs and IAP SSH proxy arguments.

### 2. Configure Ansible & Secrets
1. Edit `ansible/ansible.cfg` and set `remote_user` to your OS Login POSIX username.
2. Create an encrypted Ansible Vault file for your database password:
   ```bash
   cd ../ansible
   ansible-vault create group_vars/vault.yml
   # Add: vault_zabbix_db_password: "YourStrongPasswordHere"
   ```

### 3. Verify Connectivity & Deploy (Ansible)
```bash
ansible all -m ping
ansible-playbook site.yml --ask-vault-pass
```

### 4. Tear Down
```bash
cd ../terraform
terraform destroy
```
