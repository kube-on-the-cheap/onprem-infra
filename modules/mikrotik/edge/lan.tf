resource "routeros_interface_bridge" "lan" {
  name      = "bridge"
  comment   = "The default LAN bridge interface"
  admin_mac = "F4:1E:57:EB:47:D7"
  auto_mac  = false
}

resource "routeros_ip_address" "lan" {
  address   = "192.168.20.1/24"
  interface = routeros_interface_bridge.lan.name
  network   = "192.168.20.0"
  comment   = "LAN interface"
}

resource "routeros_interface_list" "lan" {
  name    = "LAN"
  comment = "All LAN-facing interfaces"
}

resource "routeros_interface_list_member" "lan_bridge" {
  interface = routeros_interface_bridge.lan.name
  list      = routeros_interface_list.lan.name
}

# LACP bond towards SW-01 (OpenWRT). The switch side must run 802.3ad as well.
resource "routeros_interface_bonding" "sw01" {
  name                 = local.sw01_bond_name
  slaves               = [routeros_interface_ethernet.ether3.name, routeros_interface_ethernet.ether4.name]
  mode                 = "802.3ad"
  lacp_rate            = "30secs"
  transmit_hash_policy = "layer-2-and-3"
  comment              = "LACP to SW-01"
}

locals {
  # Static so it can key the bridge port for_each below.
  sw01_bond_name = "bond-sw01"

  # ether2 is WAN, ether3/ether4 are bond-sw01 slaves.
  lan_interfaces = concat(
    ["ether1"],
    [for x in range(5, 9) : format("ether%s", x)],
    ["sfp-sfpplus1", local.sw01_bond_name]
  )
}

# Bridge ports - all LAN interfaces connected to the bridge
resource "routeros_interface_bridge_port" "lan_interfaces" {
  for_each  = toset(local.lan_interfaces)
  bridge    = routeros_interface_bridge.lan.name
  interface = each.value
  comment   = "Interface ${each.value} belongs to the LAN bridge"

  # The bond must exist before it can be added as a bridge port.
  depends_on = [routeros_interface_bonding.sw01]
}

# INFO: for comparison, you can do the explicit format, but for the bridge assignment it doesn't make much sense
#
# resource "routeros_interface_bridge_port" "ether2" {
#   bridge    = routeros_interface_bridge.lan.name
#   interface = "ether2"
#   comment   = "defconf"
# }
#
# resource "routeros_interface_bridge_port" "ether3" {
#   bridge    = routeros_interface_bridge.lan.name
#   interface = "ether3"
#   comment   = "defconf"
# }
