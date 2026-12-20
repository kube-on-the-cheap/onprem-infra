# Devices, interfaces and cables of the site.
#
# Descriptions and labels that name rooms or people come from
# var.descriptions and var.patch_panel_labels (SOPS); the ones here are generic.
#
# Recorded 2026-12-20 from the devices themselves: RouterOS (`/interface`,
# `/interface bridge port`, `/system routerboard`), OpenWrt (sysfs, `ubus call
# system board`, `iw`), DSM (sysfs, synoinfo), and `talosctl get links` for the
# Kubernetes nodes. Cables were checked against the MAC tables of RTR-01,
# SW-01 and SW-02 unless their description says otherwise. Home Assistant has
# no SSH, so only its LAN NIC is known.
#
# Interface types are NetBox slugs. MACs are recorded on the interfaces that
# own them; bridges reuse the MAC of a member port (RouterOS admin_mac, OpenWrt
# br-lan), so the same address can appear twice.
locals {
  device_types = {
    rb5009         = { manufacturer = "mikrotik", model = "RB5009UPr+S+" }
    rb2011         = { manufacturer = "mikrotik", model = "RB2011UiAS" }
    hpe_1920_24g   = { manufacturer = "hpe", model = "1920-24G", part_number = "JG924A" }
    mr42           = { manufacturer = "cisco_meraki", model = "MR42" }
    mr52           = { manufacturer = "cisco_meraki", model = "MR52" }
    sa6400         = { manufacturer = "synology", model = "SA6400" }
    rpi4b          = { manufacturer = "raspberrypi", model = "Raspberry Pi 4 Model B", u_height = 0, subdevice_role = "child" }
    rpi5           = { manufacturer = "raspberrypi", model = "Raspberry Pi 5", u_height = 0, subdevice_role = "child" }
    topton_n150    = { manufacturer = "topton", model = "N150 barebone", description = "Intel N150 mini PC, 4x Intel 2.5GbE (igc)" }
    smart_ups_1000 = { manufacturer = "apc", model = "Smart-UPS 1000", part_number = "SUA1000I", description = "Tower, 230 V, USB and serial; 8x IEC C13 outlets (two rows of four), IEC C14 inlet", airflow = "passive", weight = 8, weight_unit = "kg", comments = "https://www.se.com/it/it/product/SUA1000I/apc-smartups-1000-va-usb-e-seriale-230-v/" }
    patch_panel_15 = { manufacturer = "generic", model = "15-port 8P8C patch panel" }
    rs01           = { manufacturer = "52pi", model = "RS01", description = "1U rack mount for two Raspberry Pi 5/4B", subdevice_role = "parent" }
    shelf_2u       = { manufacturer = "generic", model = "2U rack shelf", u_height = 2, full_depth = false }
    pdu_8          = { manufacturer = "generic", model = "8-outlet rack power strip", full_depth = false }
    poe_48v        = { manufacturer = "alvarion", model = "48V PoE injector", u_height = 0 }
    eolo_cpe       = { manufacturer = "eolo", model = "CPE", description = "Outdoor antenna supplied by Eolo; model unknown", u_height = 0 }
  }

  # RouterOS ports 2-8 of the RB5009 are 1G; ether1 is 2.5G.
  rtr_01_ports = {
    ether1       = { type = "2.5gbase-t", mac = "F4:1E:57:EB:47:D6", bridge = "bridge", description = "NAS (2.5G)" }
    ether2       = { type = "1000base-t", mac = "F4:1E:57:EB:47:D7", description = "WAN: Eolo CPE via INJ-01, PPPoE pppoe-out1" }
    ether3       = { type = "1000base-t", mac = "F4:1E:57:EB:47:D8", bridge = "bridge", description = "SW-01 lan24 (single uplink; never add a second link)" }
    ether4       = { type = "1000base-t", mac = "F4:1E:57:EB:47:D9", bridge = "bridge", description = "Spare. Never cable it to SW-01: a second link loops", enabled = false }
    ether5       = { type = "1000base-t", mac = "F4:1E:57:EB:47:DA", bridge = "bridge", description = "Home Assistant (Technitium)" }
    ether6       = { type = "1000base-t", mac = "F4:1E:57:EB:47:DB", bridge = "bridge", poe_mode = "pse", description = "AP-01 via PP-01 port 1" }
    ether7       = { type = "1000base-t", mac = "F4:1E:57:EB:47:DC", bridge = "bridge", poe_mode = "pse", description = "AP-02" }
    ether8       = { type = "1000base-t", mac = "F4:1E:57:EB:47:DD", bridge = "bridge", poe_mode = "pse", description = "AP-03 via PP-01 port 15" }
    sfp-sfpplus1 = { type = "10gbase-x-sfpp", mac = "F4:1E:57:EB:47:DE", bridge = "bridge" }
    bridge       = { type = "bridge", mac = "F4:1E:57:EB:47:D7", description = "LAN bridge (admin_mac = ether2's MAC)" }
  }

  # SW-01: lan1-24 copper, lan25-28 SFP, all in the `switch` bridge. The
  # management address lives on switch.1.
  sw_01_ports = merge(
    { for n in range(1, 25) : "lan${n}" => { type = "1000base-t", bridge = "switch" } },
    { for n in range(25, 29) : "lan${n}" => { type = "1000base-x-sfp", bridge = "switch" } },
    {
      lan3       = { type = "1000base-t", bridge = "switch", description = "PP-01 port 2" }
      lan8       = { type = "1000base-t", bridge = "switch", description = "pi1" }
      lan18      = { type = "1000base-t", bridge = "switch", description = "minipc1" }
      lan22      = { type = "1000base-t", bridge = "switch", description = "SW-02 ether5 via PP-01 port 13" }
      lan24      = { type = "1000base-t", bridge = "switch", description = "Uplink to RTR-01 ether3" }
      switch     = { type = "bridge", mac = "5C:8A:38:9F:0E:52" }
      "switch.1" = { type = "virtual", parent = "switch", description = "Management (VLAN 1)" }
    },
  )

  # RB2011UiAS: ether1-5 are 1G, ether6-10 are 100M.
  sw_02_ports = {
    ether1  = { type = "1000base-t", mac = "4C:5E:0C:F3:53:0A", bridge = "bridge" }
    ether2  = { type = "1000base-t", mac = "4C:5E:0C:F3:53:0B", bridge = "bridge", description = "Shield TV" }
    ether3  = { type = "1000base-t", mac = "4C:5E:0C:F3:53:0C", bridge = "bridge", description = "Samsung SmartTV" }
    ether4  = { type = "1000base-t", mac = "4C:5E:0C:F3:53:0D", bridge = "bridge" }
    ether5  = { type = "1000base-t", mac = "4C:5E:0C:F3:53:0E", bridge = "bridge", description = "Uplink to SW-01 lan22 via PP-01 port 13" }
    ether6  = { type = "100base-tx", mac = "4C:5E:0C:F3:53:0F", bridge = "bridge" }
    ether7  = { type = "100base-tx", mac = "4C:5E:0C:F3:53:10", bridge = "bridge" }
    ether8  = { type = "100base-tx", mac = "4C:5E:0C:F3:53:11", bridge = "bridge" }
    ether9  = { type = "100base-tx", mac = "4C:5E:0C:F3:53:12", bridge = "bridge" }
    ether10 = { type = "100base-tx", mac = "4C:5E:0C:F3:53:13", bridge = "bridge" }
    sfp1    = { type = "1000base-x-sfp", mac = "4C:5E:0C:F3:53:09", bridge = "bridge" }
    bridge  = { type = "bridge", mac = "4C:5E:0C:F3:53:0B", description = "LAN bridge" }
  }

  # Placement keys: rack = true puts a device in the understairs rack;
  # position/face place it (see rack.tf). Children of a device bay and devices
  # on SHELF-01 are in the rack without a position.
  devices = {
    rtr_01 = {
      name        = "RTR-01", type = "rb5009", role = "router", platform = "routeros", serial = "HJB0A9RGCRQ"
      description = "Edge router (Terraform: modules/mikrotik/edge)"
      rack        = true, position = 3, face = "front"
      interfaces  = local.rtr_01_ports
      power_ports = { power = {} }
    }
    sw_01 = {
      name        = "SW-01", type = "hpe_1920_24g", role = "switch", platform = "openwrt"
      description = "Rack switch, configured by hand (OpenWrt, no LACP)"
      rack        = true, position = 4, face = "front"
      interfaces  = local.sw_01_ports
      power_ports = { power = {} }
    }
    sw_02 = {
      name        = "SW-02", type = "rb2011", role = "switch", platform = "routeros", serial = "608504C75971"
      description = "Downstairs switch (Terraform: modules/mikrotik/downstairs)"
      interfaces  = local.sw_02_ports
    }
    ap_01 = {
      name = "AP-01", type = "mr42", role = "access_point", platform = "openwrt"
      interfaces = {
        eth0       = { type = "1000base-t", mac = "AC:17:C8:07:45:23", bridge = "br-lan", poe_mode = "pd" }
        "phy0-ap0" = { type = "ieee802.11n", mac = "AC:17:C8:07:45:25", bridge = "br-lan", description = "2.4 GHz" }
        "phy1-ap0" = { type = "ieee802.11ac", mac = "AC:17:C8:07:45:24", bridge = "br-lan", description = "5 GHz" }
        "br-lan"   = { type = "bridge" }
      }
    }
    ap_02 = {
      name = "AP-02", type = "mr52", role = "access_point", platform = "openwrt"
      interfaces = {
        eth0       = { type = "1000base-t", mac = "E0:CB:BC:50:BD:B6", bridge = "br-lan", poe_mode = "pd" }
        eth1       = { type = "1000base-t", mac = "E0:CB:BC:50:BD:B7", description = "No link" }
        "phy1-ap0" = { type = "ieee802.11ac", mac = "E0:CB:BC:50:BD:B9", bridge = "br-lan", description = "5 GHz" }
        "phy2-ap0" = { type = "ieee802.11n", mac = "E0:CB:BC:50:BD:B8", bridge = "br-lan", description = "2.4 GHz" }
        "br-lan"   = { type = "bridge" }
      }
    }
    ap_03 = {
      name = "AP-03", type = "mr42", role = "access_point", platform = "openwrt"
      interfaces = {
        eth0       = { type = "1000base-t", mac = "88:15:44:AB:50:04", bridge = "br-lan", poe_mode = "pd" }
        "phy0-ap0" = { type = "ieee802.11ac", mac = "88:15:44:AB:50:05", bridge = "br-lan", description = "5 GHz" }
        "phy2-ap0" = { type = "ieee802.11n", mac = "88:15:44:AB:50:07", bridge = "br-lan", description = "2.4 GHz" }
        "br-lan"   = { type = "bridge" }
      }
    }
    nas = {
      name        = "NAS", type = "sa6400", role = "storage", platform = "dsm", serial = "2270UMR8HWA07"
      description = "Synology NAS (model as reported by DSM), on SHELF-01"
      rack        = true
      interfaces = {
        eth0 = { type = "10gbase-t", mac = "6C:1F:F7:A9:00:0B", description = "Aquantia (atlantic driver). No link" }
        eth1 = { type = "2.5gbase-t", mac = "6C:1F:F7:A9:00:0C", description = "Intel (igc driver)" }
      }
      power_ports = { power = {} }
    }
    pi1 = {
      name        = "pi1", type = "rpi4b", role = "k8s_control_plane", platform = "talos"
      description = "understairs control plane (the only one), RS01 left bay"
      tags        = [local.tag.kubernetes]
      rack        = true
      interfaces = {
        end0 = { type = "1000base-t", mac = "D8:3A:DD:B3:86:1C" }
      }
    }
    minipc1 = {
      name        = "minipc1", type = "topton_n150", role = "k8s_worker", platform = "talos"
      description = "understairs worker; the only openebs-lvm node. On SHELF-01"
      tags        = [local.tag.kubernetes]
      rack        = true
      interfaces = {
        enp1s0 = { type = "2.5gbase-t", mac = "60:BE:B4:1E:19:D8" }
        enp2s0 = { type = "2.5gbase-t", mac = "60:BE:B4:1E:19:D9", description = "No link" }
        enp3s0 = { type = "2.5gbase-t", mac = "60:BE:B4:1E:19:DA", description = "No link" }
        enp4s0 = { type = "2.5gbase-t", mac = "60:BE:B4:1E:19:DB", description = "No link" }
      }
      power_ports = { power = {} }
    }
    homeassistant = {
      name        = "homeassistant", type = "rpi5", role = "home_automation", platform = "haos"
      description = "Home Assistant, Technitium DNS (only DHCP-advertised resolver), NUT for UPS-01. RS01 right bay"
      rack        = true
      interfaces = {
        eth0 = { type = "1000base-t", mac = "2C:CF:67:F2:75:1B", description = "Name assumed (no SSH)" }
      }
    }
    pp_01 = {
      name        = "PP-01", type = "patch_panel_15", role = "patch_panel"
      description = "Rack patch panel: front ports face the rack, rear ports are the in-wall runs"
      rack        = true, position = 1, face = "front"
      interfaces  = {}
    }
    rs01 = {
      name        = "RS01", type = "rs01", role = "rack_accessory"
      description = "52Pi 1U Raspberry Pi mount"
      rack        = true, position = 2, face = "front"
      interfaces  = {}
      bays        = { Left = "pi1", Right = "homeassistant" }
      power_ports = { power = { description = "Power for both Pis (how they are fed is not recorded)" } }
    }
    shelf_01 = {
      name        = "SHELF-01", type = "shelf_2u", role = "rack_accessory"
      description = "Holds NAS and minipc1"
      rack        = true, position = 8, face = "front"
      interfaces  = {}
    }
    pdu_01 = {
      name          = "PDU-01", type = "pdu_8", role = "pdu"
      description   = "Rear rail, fed by UPS-01"
      rack          = true, position = 9, face = "rear"
      interfaces    = {}
      power_ports   = { input = {} }
      power_outlets = { for n in range(1, 9) : tostring(n) => { feed = "input" } }
    }
    ups_01 = {
      name          = "UPS-01", type = "smart_ups_1000", role = "ups"
      description   = "Tower UPS on the floor next to the rack; feeds PDU-01. Monitored by Home Assistant (NUT), link not recorded"
      interfaces    = {}
      power_ports   = { input = { type = "iec-60320-c14", mark_connected = true, description = "Wall socket" } }
      power_outlets = { for n in range(1, 9) : tostring(n) => { feed = "input", type = "iec-60320-c13" } }
    }
    inj_01 = {
      name        = "INJ-01", type = "poe_48v", role = "poe_injector"
      description = "Powers the Eolo CPE. In the rack, no position. Model from memory, not checked"
      tags        = [local.tag.unverified]
      rack        = true
      interfaces  = {}
      front_ports = { LAN = { rear = "PoE" } }
      rear_ports  = { PoE = {} }
      power_ports = { power = {} }
    }
    cpe_01 = {
      name        = "CPE-01", type = "eolo_cpe", role = "wan_cpe"
      description = "Eolo outdoor antenna on the roof. Managed by Eolo: no MAC or management IP visible"
      interfaces = {
        eth0 = { type = "other", poe_mode = "pd" }
      }
    }
  }

  # Ends of a cable: "<device>/<interface>", or "<kind>:<device>/<name>" with
  # kind front, rear (pass-through ports), power (power port) or outlet.
  cables = {
    rtr_nas      = { a = "rtr_01/ether1", b = "nas/eth1" }
    rtr_inj      = { a = "rtr_01/ether2", b = "front:inj_01/LAN" }
    inj_cpe      = { a = "rear:inj_01/PoE", b = "cpe_01/eth0", description = "Outdoor run to the roof (PoE 48V)" }
    rtr_sw01     = { a = "rtr_01/ether3", b = "sw_01/lan24" }
    rtr_ha       = { a = "rtr_01/ether5", b = "homeassistant/eth0" }
    rtr_pp01     = { a = "rtr_01/ether6", b = "front:pp_01/1" }
    pp01_ap01    = { a = "rear:pp_01/1", b = "ap_01/eth0", description = "In-wall run" }
    sw01_pp02    = { a = "sw_01/lan3", b = "front:pp_01/2" }
    rtr_ap02     = { a = "rtr_01/ether7", b = "ap_02/eth0" }
    rtr_pp15     = { a = "rtr_01/ether8", b = "front:pp_01/15" }
    pp15_ap03    = { a = "rear:pp_01/15", b = "ap_03/eth0", description = "In-wall run" }
    sw01_pp13    = { a = "sw_01/lan22", b = "front:pp_01/13" }
    pp13_sw02    = { a = "rear:pp_01/13", b = "sw_02/ether5", description = "In-wall run" }
    sw01_pi1     = { a = "sw_01/lan8", b = "pi1/end0", description = "Port from the 2026-12-11 audit; link up on both ends, MAC not in SW-01's software MAC table (hardware offload)" }
    sw01_minipc1 = { a = "sw_01/lan18", b = "minipc1/enp1s0", description = "Port from the 2026-12-11 audit; link up on both ends, MAC not in SW-01's software MAC table (hardware offload)" }

    # Power. The strip outlet order is assumed (recorded 2026-12-20).
    ups_pdu  = { a = "outlet:ups_01/1", b = "power:pdu_01/input", type = "power" }
    pdu_rtr  = { a = "outlet:pdu_01/1", b = "power:rtr_01/power", type = "power", tags = [local.tag.unverified] }
    pdu_sw01 = { a = "outlet:pdu_01/2", b = "power:sw_01/power", type = "power", tags = [local.tag.unverified] }
    pdu_nas  = { a = "outlet:pdu_01/3", b = "power:nas/power", type = "power", tags = [local.tag.unverified] }
    pdu_mini = { a = "outlet:pdu_01/4", b = "power:minipc1/power", type = "power", tags = [local.tag.unverified] }
    pdu_rs01 = { a = "outlet:pdu_01/5", b = "power:rs01/power", type = "power", tags = [local.tag.unverified] }
    pdu_inj  = { a = "outlet:pdu_01/6", b = "power:inj_01/power", type = "power", tags = [local.tag.unverified] }
  }

  # PP-01, in panel order. Front port N maps to rear port N (the in-wall run);
  # labels come from var.patch_panel_labels. `in_use` ports with no far end
  # recorded are marked connected.
  patch_panel_ports = {
    for n in range(1, 16) : tostring(n) => { in_use = contains([1, 2, 13, 14, 15], n) }
  }

  cabled_rear_ports = toset(flatten([
    for c in local.cables : [for e in [c.a, c.b] : trimprefix(e, "rear:") if startswith(e, "rear:")]
  ]))

  interfaces = merge([
    for dk, d in local.devices : {
      for ik, i in d.interfaces : "${dk}/${ik}" => merge(i, {
        device      = dk
        name        = ik
        description = lookup(var.descriptions.interfaces, "${dk}/${ik}", try(i.description, null))
      })
    }
  ]...)

  # Bridges first: member ports and sub-interfaces reference them.
  bridge_interfaces = { for k, i in local.interfaces : k => i if i.type == "bridge" }
  port_interfaces   = { for k, i in local.interfaces : k => i if i.type != "bridge" }

  interface_id = merge(
    { for k, i in netbox_device_interface.bridge : k => i.id },
    { for k, i in netbox_device_interface.port : k => i.id },
  )

  # Other device components, keyed "<device>/<name>" like interfaces.
  components = {
    for kind in ["power_ports", "power_outlets", "front_ports", "rear_ports", "bays"] : kind => merge([
      for dk, d in local.devices : {
        for ck, c in try(d[kind], {}) : "${dk}/${ck}" => { device = dk, name = ck, spec = c }
      }
    ]...)
  }
  device_bays = { for k, b in local.components.bays : k => { device = b.device, name = b.name, child = b.spec } }

  # Cable ends resolved to NetBox ids, per termination attribute.
  endpoint_id = {
    interface = local.interface_id
    front = merge(
      { for k, p in netbox_device_front_port.pp_01 : "pp_01/${k}" => p.id },
      { for k, p in netbox_device_front_port.this : k => p.id },
    )
    rear = merge(
      { for k, p in netbox_device_rear_port.pp_01 : "pp_01/${k}" => p.id },
      { for k, p in netbox_device_rear_port.this : k => p.id },
    )
    power  = { for k, p in netbox_device_power_port.this : k => p.id }
    outlet = { for k, p in netbox_device_power_outlet.this : k => p.id }
  }
  termination_attribute = {
    interface = "device_interface_ids"
    front     = "front_port_ids"
    rear      = "rear_port_ids"
    power     = "power_port_ids"
    outlet    = "power_outlet_ids"
  }
  cable_ends = {
    for k, c in local.cables : k => {
      for side in ["a", "b"] : side => {
        kind = strcontains(c[side], ":") ? split(":", c[side])[0] : "interface"
        key  = strcontains(c[side], ":") ? split(":", c[side])[1] : c[side]
      }
    }
  }
}

resource "netbox_device_type" "this" {
  for_each        = local.device_types
  manufacturer_id = netbox_manufacturer.this[each.value.manufacturer].id
  model           = each.value.model
  slug            = replace(each.key, "_", "-")
  part_number     = try(each.value.part_number, null)
  description     = try(each.value.description, null)
  u_height        = try(each.value.u_height, null)
  is_full_depth   = try(each.value.full_depth, null)
  subdevice_role  = try(each.value.subdevice_role, null)
  airflow         = try(each.value.airflow, null)
  weight          = try(each.value.weight, null)
  weight_unit     = try(each.value.weight_unit, null)
  comments        = try(each.value.comments, null)
}

resource "netbox_device" "this" {
  for_each       = local.devices
  name           = each.value.name
  device_type_id = netbox_device_type.this[each.value.type].id
  role_id        = netbox_device_role.this[each.value.role].id
  platform_id    = try(netbox_platform.this[each.value.platform].id, null)
  site_id        = netbox_site.this.id
  location_id    = try(netbox_location.this[try(each.value.rack, false) ? var.rack_location : var.device_locations[each.key]].id, null)
  serial         = try(each.value.serial, null)
  rack_id        = try(each.value.rack, false) ? netbox_rack.understairs.id : null
  rack_position  = try(each.value.position, null)
  rack_face      = try(each.value.face, null)
  status         = "active"
  description    = lookup(var.descriptions.devices, each.key, try(each.value.description, null))
  tags           = try(each.value.tags, [])
}

resource "netbox_device_interface" "bridge" {
  for_each    = local.bridge_interfaces
  device_id   = netbox_device.this[each.value.device].id
  name        = each.value.name
  type        = each.value.type
  description = try(each.value.description, null)
}

resource "netbox_device_interface" "port" {
  for_each                   = local.port_interfaces
  device_id                  = netbox_device.this[each.value.device].id
  name                       = each.value.name
  type                       = each.value.type
  enabled                    = try(each.value.enabled, true)
  mark_connected             = try(each.value.mark_connected, false)
  poe_mode                   = try(each.value.poe_mode, null)
  bridge_id                  = try(netbox_device_interface.bridge["${each.value.device}/${each.value.bridge}"].id, null)
  parent_device_interface_id = try(netbox_device_interface.bridge["${each.value.device}/${each.value.parent}"].id, null)
  description                = try(each.value.description, null)
}

resource "netbox_mac_address" "interface" {
  for_each            = { for k, i in local.interfaces : k => i if try(i.mac, null) != null }
  mac_address         = each.value.mac
  device_interface_id = local.interface_id[each.key]
  description         = "${local.devices[each.value.device].name} ${each.value.name}"
}

resource "netbox_device_interface_primary_mac_address" "this" {
  for_each            = netbox_mac_address.interface
  device_interface_id = each.value.device_interface_id
  mac_address_id      = each.value.id
}

# Terraform creates cables in parallel. When both halves of a path through
# PP-01 are created in the same apply, NetBox can cache an incomplete path for
# one end (2026-12-20: RTR-01 ether6 to AP-01). Afterwards run
#   kubectl -n netbox exec deploy/netbox-worker -- /opt/netbox/venv/bin/python \
#     /opt/netbox/netbox/manage.py trace_paths --force --no-input

resource "netbox_cable" "this" {
  for_each = local.cables
  a_side = {
    for kind, attr in local.termination_attribute : attr =>
    local.cable_ends[each.key].a.kind == kind ? [local.endpoint_id[kind][local.cable_ends[each.key].a.key]] : null
  }
  b_side = {
    for kind, attr in local.termination_attribute : attr =>
    local.cable_ends[each.key].b.kind == kind ? [local.endpoint_id[kind][local.cable_ends[each.key].b.key]] : null
  }
  type        = try(each.value.type, null)
  status      = "connected"
  description = lookup(var.descriptions.cables, each.key, try(each.value.description, null))
  tags        = try(each.value.tags, [])
}

# Primary IPv4 per device, from the host entries in addresses.tf.
resource "netbox_primary_ip" "this" {
  for_each = {
    for k, h in local.hosts : split("/", h.interface)[0] => k
    if try(h.interface, null) != null && !strcontains(h.ip, ":")
  }
  device_id     = netbox_device.this[each.key].id
  ip_address_id = netbox_ip_address.this[each.value].id
}

resource "netbox_device_rear_port" "pp_01" {
  for_each       = local.patch_panel_ports
  device_id      = netbox_device.this["pp_01"].id
  name           = each.key
  label          = lookup(var.patch_panel_labels, each.key, null)
  type           = "8p8c"
  positions      = 1
  mark_connected = try(each.value.in_use, false) && !contains(local.cabled_rear_ports, "pp_01/${each.key}")
  description    = try(each.value.in_use, false) ? null : "Unused"
}

resource "netbox_device_front_port" "pp_01" {
  for_each     = local.patch_panel_ports
  device_id    = netbox_device.this["pp_01"].id
  name         = each.key
  label        = lookup(var.patch_panel_labels, each.key, null)
  type         = "8p8c"
  rear_port_id = netbox_device_rear_port.pp_01[each.key].id
  description  = try(each.value.in_use, false) ? null : "Unused"
}

# Pass-through ports of devices other than PP-01 (the PoE injector).
resource "netbox_device_rear_port" "this" {
  for_each  = local.components.rear_ports
  device_id = netbox_device.this[each.value.device].id
  name      = each.value.name
  type      = "8p8c"
  positions = 1
}

resource "netbox_device_front_port" "this" {
  for_each     = local.components.front_ports
  device_id    = netbox_device.this[each.value.device].id
  name         = each.value.name
  type         = "8p8c"
  rear_port_id = netbox_device_rear_port.this["${each.value.device}/${each.value.spec.rear}"].id
}

resource "netbox_device_power_port" "this" {
  for_each       = local.components.power_ports
  device_id      = netbox_device.this[each.value.device].id
  name           = each.value.name
  type           = try(each.value.spec.type, null)
  mark_connected = try(each.value.spec.mark_connected, false)
  description    = try(each.value.spec.description, null)
}

resource "netbox_device_power_outlet" "this" {
  for_each      = local.components.power_outlets
  device_id     = netbox_device.this[each.value.device].id
  name          = each.value.name
  type          = try(each.value.spec.type, null)
  power_port_id = netbox_device_power_port.this["${each.value.device}/${each.value.spec.feed}"].id
}
