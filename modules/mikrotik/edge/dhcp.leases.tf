resource "routeros_ip_dhcp_server_lease" "hass" {
  address     = "192.168.20.200"
  mac_address = "2C:CF:67:F2:75:1B"
  server      = routeros_ip_dhcp_server.dhcp_server.name
  comment     = "Home Assistant Pi5 (Technitium DNS recursor)"
}

resource "routeros_ip_dhcp_server_lease" "nasser" {
  address     = "192.168.20.16"
  mac_address = "B0:5A:DA:87:4A:D0"
  server      = routeros_ip_dhcp_server.dhcp_server.name
  comment     = "NASser"
}

resource "routeros_ip_dhcp_server_lease" "nas" {
  address     = "192.168.20.15"
  mac_address = "6C:1F:F7:A9:00:0C"
  server      = routeros_ip_dhcp_server.dhcp_server.name
  comment     = "NAS"
}

# ---

# minipc1 (Topton N150). Its static lease was made by hand (*42E, comment
# `worker1`) and adopted on 2026-12-20. Keep .116: the Talos Taskfile, the NAS
# Vector config and NetBox refer to it. The stale `minipc` lease
# (192.168.20.112, 48:21:0B:37:9E:00, unseen for 45 weeks) was deleted the
# same day.
resource "routeros_ip_dhcp_server_lease" "minipc1" {
  address     = "192.168.20.116"
  mac_address = "60:BE:B4:1E:19:D8" # enp1s0
  server      = routeros_ip_dhcp_server.dhcp_server.name
  comment     = "minipc1"
}

resource "routeros_ip_dhcp_server_lease" "pi4" {
  address     = "192.168.20.110"
  mac_address = "D8:3A:DD:B3:86:1C"
  server      = routeros_ip_dhcp_server.dhcp_server.name
  comment     = "pi4"
}

# ---

resource "routeros_ip_dhcp_server_lease" "simpleton" {
  address     = "192.168.20.111"
  mac_address = "42:AE:F3:F6:27:FF"
  # client_id   = "1:42:ae:f3:f6:27:ff"
  server  = routeros_ip_dhcp_server.dhcp_server.name
  comment = "simpleton"
}

resource "routeros_ip_dhcp_server_lease" "rainbowparty" {
  address     = "192.168.20.125"
  mac_address = "3C:7C:3F:1D:81:66"
  # client_id   = "1:3c:7c:3f:1d:81:66"
  server  = routeros_ip_dhcp_server.dhcp_server.name
  comment = "RainbowParty"
}

# ---

# Made by hand on the router (*485) and adopted on 2026-12-20.
resource "routeros_ip_dhcp_server_lease" "hp_printer" {
  address     = "192.168.20.99"
  mac_address = "84:2A:FD:42:AF:F7"
  server      = routeros_ip_dhcp_server.dhcp_server.name
  comment     = "HP Printer"
}
