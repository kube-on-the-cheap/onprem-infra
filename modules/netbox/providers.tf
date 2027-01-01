terraform {
  required_providers {
    netbox = {
      source = "e-breuninger/netbox"
      # v6.0.x is tested against NetBox 4.6.8 - 4.6.10. Bump together with
      # the NetBox image in the apps repo.
      version = "~> 6.0.1"
    }
  }
  backend "gcs" {}
}

# Configured through NETBOX_SERVER_URL and NETBOX_API_TOKEN, set by
# config/understairs/netbox/terragrunt.hcl.
provider "netbox" {
}
