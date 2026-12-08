resource "routeros_ip_firewall_nat" "masquerade" {
  chain              = "srcnat"
  action             = "masquerade"
  ipsec_policy       = "out,none"
  out_interface_list = routeros_interface_list.wan.name
  comment            = "defconf: masquerade"
}

resource "routeros_ip_firewall_nat" "dstnat_transmission" {
  for_each = toset(["tcp", "udp"])

  chain             = "dstnat"
  action            = "dst-nat"
  protocol          = each.value
  dst_port          = "51413"
  in_interface_list = routeros_interface_list.wan.name
  to_addresses      = routeros_ip_dhcp_server_lease.nas.address
  comment           = "Transmission peer port (${each.value}) to NAS"
}
