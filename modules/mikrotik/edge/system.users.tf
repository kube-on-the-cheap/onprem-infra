# NOTE: open question, does it make sense to have static passwords for these users? Perhaps when I'll have a central identity...

# --- Admin User ---
resource "routeros_system_user" "admin" {
  name     = "admin"
  group    = "full"
  comment  = "Administrator account"
  disabled = false
}

variable "admin_ssh_public_keys" {
  description = <<-EOT
    SSH public keys for admin user authentication, keyed by a short name (e.g. the host).
    Each must be in OpenSSH public key format starting with 'ssh-rsa' or 'ssh-ed25519'.
    Example: { laptop = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC6... user@host" }

    Note: RouterOS 7.7+ required for ed25519 keys. RSA keys are most compatible.
    Generate with: ssh-keygen -t rsa -b 4096
  EOT
  # Not sensitive: these are public keys, and for_each cannot iterate a sensitive map.
  type = map(string)
}

resource "routeros_system_user_sshkeys" "admin_keys" {
  for_each = var.admin_ssh_public_keys

  user    = routeros_system_user.admin.name
  key     = each.value
  comment = "Admin SSH public key (${each.key})"
}

# The single pre-existing key is the simpleton one; keep it instead of recreating it.
moved {
  from = routeros_system_user_sshkeys.admin_key
  to   = routeros_system_user_sshkeys.admin_keys["simpleton"]
}

# --- Terraform Admin User ---
resource "routeros_system_user" "tfadmin" {
  name     = "tfadmin"
  group    = "full"
  comment  = "Terraform User"
  address  = "192.168.20.0/24"
  disabled = false
}

# --- Home Assitant User and Group ---
variable "home_assistant_credentials" {
  description = "Credentials for the Home Assistant API user."
  type = object({
    username = string
    password = string
  })
  sensitive = true
}

resource "routeros_system_user_group" "homeassistant" {
  name   = "homeassistant"
  policy = ["read", "api", "test"]
}

resource "routeros_system_user" "homeassistant" {
  name     = var.home_assistant_credentials.username
  password = var.home_assistant_credentials.password
  group    = routeros_system_user_group.homeassistant.name
  disabled = false
}
