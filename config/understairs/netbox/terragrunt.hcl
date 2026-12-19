terraform {
  source = "../../..//modules/netbox/"

  extra_arguments "provider_config" {
    commands = ["plan", "apply", "refresh", "import", "destroy", "state"]
    env_vars = {
      NETBOX_SERVER_URL = "https://netbox.homelab.blacksd.dev"
      NETBOX_API_TOKEN  = local.netbox_credentials.api_token
    }
  }
}

include "general" {
  path = find_in_parent_folders("general.include.hcl")
}

locals {
  netbox_credentials = yamldecode(sops_decrypt_file("./netbox_credentials.sops.yaml"))
}
