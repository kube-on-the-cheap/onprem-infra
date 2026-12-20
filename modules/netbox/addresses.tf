# Known hosts on the LAN. `interface` links an address to a device interface
# in devices.tf; entries without one are DHCP leases or VIPs.
#
# Recorded 2026-12-19. "active" hosts answered ping and their MAC was read from
# ARP; the Kubernetes nodes were also checked with `talosctl get links`.
# "reserved" entries are static DHCP leases whose host was offline.
locals {
  hosts = {
    rtr_01 = {
      ip          = "192.168.20.1/24"
      interface   = "rtr_01/bridge"
      dns_name    = "rtr-01.homelab.internal"
      description = "RTR-01 edge router (MikroTik RB5009UPr+S+), LAN bridge `bridge` (MAC is its admin_mac)"
    }
    ap_01 = {
      ip          = "192.168.20.5/24"
      interface   = "ap_01/br-lan"
      dns_name    = "ap-01.homelab.internal"
      description = "AP-01 (Meraki MR42, OpenWrt), RTR-01 ether6"
    }
    ap_02 = {
      ip          = "192.168.20.6/24"
      interface   = "ap_02/br-lan"
      dns_name    = "ap-02.homelab.internal"
      description = "AP-02 (Meraki MR52, OpenWrt), RTR-01 ether7"
    }
    ap_03 = {
      ip          = "192.168.20.7/24"
      interface   = "ap_03/br-lan"
      dns_name    = "ap-03.homelab.internal"
      description = "AP-03 (Meraki MR42, OpenWrt), RTR-01 ether8"
    }
    sw_01 = {
      ip          = "192.168.20.10/24"
      interface   = "sw_01/switch.1"
      dns_name    = "sw-01.homelab.internal"
      description = "SW-01 (HPE 1920-24G JG924A, OpenWrt), uplink lan24 to RTR-01 ether3"
    }
    sw_02 = {
      ip          = "192.168.20.11/24"
      interface   = "sw_02/bridge"
      dns_name    = "sw-02.homelab.internal"
      description = "SW-02 downstairs switch (MikroTik RB2011UiAS)"
    }
    nas = {
      ip          = "192.168.20.15/24"
      interface   = "nas/eth1"
      dns_name    = "nas.homelab.internal"
      description = "NAS (Synology SA6400), 2.5G port on RTR-01 ether1. Lease `nas`"
      tags        = [local.tag.dhcp_static_lease]
    }
    nasser = {
      ip          = "192.168.20.16/24"
      mac         = "B0:5A:DA:87:4A:D0"
      status      = "reserved"
      description = "Lease `nasser` (comment NASser). Host offline; purpose unknown"
      tags        = [local.tag.dhcp_static_lease, local.tag.unverified]
    }
    hp_printer = {
      ip          = "192.168.20.99/24"
      mac         = "84:2A:FD:42:AF:F7"
      description = "HP printer (DHCP host name HP42AFF7), last seen 2026-12-19. Lease `hp_printer`"
      tags        = [local.tag.dhcp_static_lease]
    }
    pi1 = {
      ip          = "192.168.20.110/24"
      interface   = "pi1/end0"
      description = "pi1, Kubernetes control plane (Raspberry Pi 4B, Talos), end0 on SW-01 lan8. Lease `pi4`"
      tags        = [local.tag.dhcp_static_lease, local.tag.kubernetes]
    }
    simpleton = {
      ip          = "192.168.20.111/24"
      mac         = "42:AE:F3:F6:27:FF"
      status      = "reserved"
      description = "Lease `simpleton`. Host offline; locally administered MAC (possibly randomized)"
      tags        = [local.tag.dhcp_static_lease, local.tag.unverified]
    }
    minipc1 = {
      ip          = "192.168.20.116/24"
      interface   = "minipc1/enp1s0"
      description = "minipc1, Kubernetes worker (Topton N150 barebone, Talos), enp1s0 on SW-01 lan18. Lease `minipc1`"
      tags        = [local.tag.dhcp_static_lease, local.tag.kubernetes]
    }
    rainbowparty = {
      ip          = "192.168.20.125/24"
      mac         = "3C:7C:3F:1D:81:66"
      status      = "reserved"
      description = "Lease `rainbowparty` (comment RainbowParty). Host offline"
      tags        = [local.tag.dhcp_static_lease, local.tag.unverified]
    }
    homeassistant = {
      ip          = "192.168.20.200/24"
      interface   = "homeassistant/eth0"
      dns_name    = "homeassistant.homelab.internal"
      description = "Home Assistant Pi5: Technitium DNS (dns.homelab.internal, the only DHCP-advertised resolver) and NUT for the rack UPS. RTR-01 ether5. Lease `hass`"
      tags        = [local.tag.dhcp_static_lease]
    }
    envoy_internal = {
      ip          = "192.168.20.240/24"
      role        = "vip"
      description = "Envoy Gateway `internal` LoadBalancer (envoy-gateway-system), announced by Cilium from minipc1"
      tags        = [local.tag.kubernetes]
    }
    envoy_external = {
      ip          = "192.168.20.241/24"
      role        = "vip"
      description = "Envoy Gateway `external` LoadBalancer (envoy-gateway-system), announced by Cilium from minipc1"
      tags        = [local.tag.kubernetes]
    }
    pi1_v6 = {
      ip          = "fda5:7314:cfb6:f139:da3a:ddff:feb3:861c/64"
      interface   = "pi1/end0"
      status      = "slaac"
      description = "pi1 end0 SLAAC"
      tags        = [local.tag.kubernetes]
    }
    minipc1_v6 = {
      ip          = "fda5:7314:cfb6:f139:62be:b4ff:fe1e:19d8/64"
      interface   = "minipc1/enp1s0"
      status      = "slaac"
      description = "minipc1 enp1s0 SLAAC"
      tags        = [local.tag.kubernetes]
    }
  }
}

resource "netbox_ip_address" "this" {
  for_each            = local.hosts
  ip_address          = each.value.ip
  device_interface_id = try(local.interface_id[each.value.interface], null)
  status              = try(each.value.status, "active")
  role                = try(each.value.role, null)
  dns_name            = try(each.value.dns_name, null)
  description         = each.value.description
  tags                = try(each.value.tags, [])
}

# MACs of hosts without a device (DHCP leases only). Device MACs are in
# devices.tf, on their interfaces.
resource "netbox_mac_address" "this" {
  for_each    = { for k, v in local.hosts : k => v if try(v.mac, null) != null }
  mac_address = each.value.mac
  description = each.value.description
  tags        = try(each.value.tags, [])
}

# These MACs moved from the host entries above to the device interfaces that
# own them (2026-12-20); the blocks keep their NetBox objects.
moved {
  from = netbox_mac_address.this["rtr_01"]
  to   = netbox_mac_address.interface["rtr_01/bridge"]
}
moved {
  from = netbox_mac_address.this["ap_01"]
  to   = netbox_mac_address.interface["ap_01/eth0"]
}
moved {
  from = netbox_mac_address.this["ap_02"]
  to   = netbox_mac_address.interface["ap_02/eth0"]
}
moved {
  from = netbox_mac_address.this["ap_03"]
  to   = netbox_mac_address.interface["ap_03/eth0"]
}
moved {
  from = netbox_mac_address.this["sw_01"]
  to   = netbox_mac_address.interface["sw_01/switch"]
}
moved {
  from = netbox_mac_address.this["sw_02"]
  to   = netbox_mac_address.interface["sw_02/bridge"]
}
moved {
  from = netbox_mac_address.this["nas"]
  to   = netbox_mac_address.interface["nas/eth1"]
}
moved {
  from = netbox_mac_address.this["pi1"]
  to   = netbox_mac_address.interface["pi1/end0"]
}
moved {
  from = netbox_mac_address.this["minipc1"]
  to   = netbox_mac_address.interface["minipc1/enp1s0"]
}
moved {
  from = netbox_mac_address.this["homeassistant"]
  to   = netbox_mac_address.interface["homeassistant/eth0"]
}
