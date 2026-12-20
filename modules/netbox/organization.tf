resource "netbox_site" "this" {
  name             = var.site.name
  slug             = local.site_slug
  status           = "active"
  timezone         = "Europe/Rome"
  description      = var.site.description
  physical_address = var.site.physical_address
  latitude         = var.site.latitude
  longitude        = var.site.longitude
}

moved {
  from = netbox_site.understairs
  to   = netbox_site.this
}

resource "netbox_location" "this" {
  for_each    = var.locations
  name        = each.value.name
  slug        = replace(each.key, "_", "-")
  site_id     = netbox_site.this.id
  status      = "active"
  description = each.value.description
}

locals {
  site_slug = trim(replace(lower(var.site.name), "/[^a-z0-9]+/", "-"), "-")

  manufacturers = {
    "52pi"       = "52Pi"
    alvarion     = "Alvarion"
    eolo         = "Eolo"
    apc          = "APC"
    cisco_meraki = "Cisco Meraki"
    generic      = "Generic"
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
    patch_panel       = { name = "Patch panel", color = "607d8b" }
    rack_accessory    = { name = "Rack accessory", color = "bdbdbd" }
    pdu               = { name = "PDU", color = "ffc107" }
    poe_injector      = { name = "PoE injector", color = "ff9800" }
    wan_cpe           = { name = "WAN CPE", color = "9c27b0" }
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
