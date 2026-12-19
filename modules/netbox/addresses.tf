# Known hosts on the LAN. Not yet linked to devices or interfaces: that comes
# with the DCIM layer, which will set device_interface_id on the IP and MAC
# resources below.
#
# Recorded 2026-12-19. "active" hosts answered ping and their MAC was read from
# ARP; the Kubernetes nodes were also checked with `talosctl get links`.
# "reserved" entries are static DHCP leases whose host was offline.
locals {
  hosts = {
    rtr_01 = {
      ip          = "192.168.20.1/24"
      dns_name    = "rtr-01.homelab.internal"
      mac         = "F4:1E:57:EB:47:D7"
      description = "RTR-01 edge router (MikroTik RB5009UPr+S+), LAN bridge `bridge` (MAC is its admin_mac)"
    }
    ap_01 = {
      ip          = "192.168.20.5/24"
      dns_name    = "ap-01.homelab.internal"
      mac         = "AC:17:C8:07:45:23"
      description = "AP-01 (Meraki MR42, OpenWrt), RTR-01 ether6"
    }
    ap_02 = {
      ip          = "192.168.20.6/24"
      dns_name    = "ap-02.homelab.internal"
      mac         = "E0:CB:BC:50:BD:B6"
      description = "AP-02 (Meraki MR52, OpenWrt), RTR-01 ether7"
    }
    ap_03 = {
      ip          = "192.168.20.7/24"
      dns_name    = "ap-03.homelab.internal"
      mac         = "88:15:44:AB:50:04"
      description = "AP-03 (Meraki MR42, OpenWrt), RTR-01 ether8"
    }
    sw_01 = {
      ip          = "192.168.20.10/24"
      dns_name    = "sw-01.homelab.internal"
      mac         = "5C:8A:38:9F:0E:52"
      description = "SW-01 (HPE 1920-24G JG924A, OpenWrt), uplink lan24 to RTR-01 ether3"
    }
    sw_02 = {
      ip          = "192.168.20.11/24"
      dns_name    = "sw-02.homelab.internal"
      mac         = "4C:5E:0C:F3:53:0B"
      description = "SW-02 downstairs switch (MikroTik RB2011UiAS)"
    }
    nas = {
      ip          = "192.168.20.15/24"
      dns_name    = "nas.homelab.internal"
      mac         = "6C:1F:F7:A9:00:0C"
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
    pi1 = {
      ip          = "192.168.20.110/24"
      mac         = "D8:3A:DD:B3:86:1C"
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
    minipc_lease = {
      ip          = "192.168.20.112/24"
      mac         = "48:21:0B:37:9E:00"
      status      = "reserved"
      description = "Lease `minipc`. Host offline. Not minipc1, which runs on .116 with a different MAC"
      tags        = [local.tag.dhcp_static_lease, local.tag.unverified]
    }
    minipc1 = {
      ip          = "192.168.20.116/24"
      mac         = "60:BE:B4:1E:19:D8"
      status      = "dhcp"
      description = "minipc1, Kubernetes worker (Topton N150 barebone, Talos), enp1s0 on SW-01 lan18. Dynamic lease from the pool"
      tags        = [local.tag.kubernetes]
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
      dns_name    = "homeassistant.homelab.internal"
      mac         = "2C:CF:67:F2:75:1B"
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
      status      = "slaac"
      description = "pi1 end0 SLAAC"
      tags        = [local.tag.kubernetes]
    }
    minipc1_v6 = {
      ip          = "fda5:7314:cfb6:f139:62be:b4ff:fe1e:19d8/64"
      status      = "slaac"
      description = "minipc1 enp1s0 SLAAC"
      tags        = [local.tag.kubernetes]
    }
  }
}

resource "netbox_ip_address" "this" {
  for_each    = local.hosts
  ip_address  = each.value.ip
  status      = try(each.value.status, "active")
  role        = try(each.value.role, null)
  dns_name    = try(each.value.dns_name, null)
  description = each.value.description
  tags        = try(each.value.tags, [])
}

resource "netbox_mac_address" "this" {
  for_each    = { for k, v in local.hosts : k => v if try(v.mac, null) != null }
  mac_address = each.value.mac
  description = each.value.description
  tags        = try(each.value.tags, [])
}
