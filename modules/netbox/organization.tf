resource "netbox_site" "understairs" {
  name        = "understairs"
  slug        = "understairs"
  status      = "active"
  timezone    = "Europe/Rome"
  description = "Homelab: rack under the stairs and the downstairs network"
}

locals {
  manufacturers = {
    apc          = "APC"
    cisco_meraki = "Cisco Meraki"
    hpe          = "Hewlett Packard Enterprise"
    mikrotik     = "MikroTik"
    raspberrypi  = "Raspberry Pi"
    synology     = "Synology"
    topton       = "Topton"
  }

  device_roles = {
    router            = { name = "Router", color = "f44336" }
    switch            = { name = "Switch", color = "3f51b5" }
    access_point      = { name = "Access point", color = "00bcd4" }
    storage           = { name = "Storage", color = "795548" }
    k8s_control_plane = { name = "Kubernetes control plane", color = "326ce5" }
    k8s_worker        = { name = "Kubernetes worker", color = "5c8df6" }
    home_automation   = { name = "Home automation", color = "4caf50" }
    ups               = { name = "UPS", color = "9e9e9e" }
  }

  platforms = {
    routeros = { name = "RouterOS", manufacturer = "mikrotik" }
    openwrt  = { name = "OpenWrt", manufacturer = null }
    talos    = { name = "Talos Linux", manufacturer = null }
    dsm      = { name = "DSM", manufacturer = "synology" }
    haos     = { name = "Home Assistant OS", manufacturer = null }
  }
}

resource "netbox_manufacturer" "this" {
  for_each = local.manufacturers
  name     = each.value
  slug     = replace(each.key, "_", "-")
}

resource "netbox_device_role" "this" {
  for_each  = local.device_roles
  name      = each.value.name
  slug      = replace(each.key, "_", "-")
  color_hex = each.value.color
}

resource "netbox_platform" "this" {
  for_each        = local.platforms
  name            = each.value.name
  slug            = each.key
  manufacturer_id = each.value.manufacturer == null ? null : netbox_manufacturer.this[each.value.manufacturer].id
}
