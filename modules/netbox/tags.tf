resource "netbox_tag" "unverified" {
  name        = "unverified"
  slug        = "unverified"
  color_hex   = "ff9800"
  description = "Taken from config or notes, but not seen on the network when it was recorded"
}

resource "netbox_tag" "dhcp_static_lease" {
  name        = "dhcp-static-lease"
  slug        = "dhcp-static-lease"
  color_hex   = "2196f3"
  description = "Static DHCP lease on RTR-01 (Terraform: modules/mikrotik/edge/dhcp.leases.tf, unless noted)"
}

resource "netbox_tag" "kubernetes" {
  name        = "kubernetes"
  slug        = "kubernetes"
  color_hex   = "326ce5"
  description = "Belongs to the understairs Kubernetes cluster"
}

locals {
  tag = {
    unverified        = netbox_tag.unverified.slug
    dhcp_static_lease = netbox_tag.dhcp_static_lease.slug
    kubernetes        = netbox_tag.kubernetes.slug
  }
}
