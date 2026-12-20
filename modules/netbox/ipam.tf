locals {
  ipam_roles = {
    lan           = "LAN"
    load_balancer = "Load balancer"
    k8s_pods      = "Kubernetes pods"
    k8s_services  = "Kubernetes services"
  }

  prefixes = {
    lan = {
      prefix      = "192.168.20.0/24"
      role        = "lan"
      description = "Flat home LAN: gateway RTR-01 (.1), DNS Technitium (.200). Also routed to the tailnet by the understairs Tailscale subnet router"
    }
    lan_ula = {
      prefix      = "fda5:7314:cfb6:f139::/64"
      role        = "lan"
      description = "IPv6 ULA seen as SLAAC on pi1 and minipc1. Not set by the RTR-01 Terraform; the advertising router is unknown"
      tags        = [local.tag.unverified]
    }
    lb_pool = {
      prefix      = "192.168.20.240/28"
      role        = "load_balancer"
      is_pool     = true
      description = "Cilium LB IPAM pool homelab-pool, L2 announcements (platform: infrastructure/cilium/overlays/understairs/lb-ippool.yaml)"
      tags        = [local.tag.kubernetes]
    }
    k8s_pods = {
      prefix      = "10.244.0.0/16"
      role        = "k8s_pods"
      status      = "container"
      description = "understairs pod subnet (Talos cluster.network.podSubnets)"
      tags        = [local.tag.kubernetes]
    }
    k8s_pods_pi1 = {
      prefix      = "10.244.0.0/24"
      role        = "k8s_pods"
      description = "Pod CIDR of node pi1"
      tags        = [local.tag.kubernetes]
    }
    k8s_pods_minipc1 = {
      prefix      = "10.244.1.0/24"
      role        = "k8s_pods"
      description = "Pod CIDR of node minipc1"
      tags        = [local.tag.kubernetes]
    }
    k8s_services = {
      prefix      = "10.96.0.0/12"
      role        = "k8s_services"
      description = "understairs service subnet (Talos cluster.network.serviceSubnets)"
      tags        = [local.tag.kubernetes]
    }
  }
}

resource "netbox_ipam_role" "this" {
  for_each = local.ipam_roles
  name     = each.value
  slug     = replace(each.key, "_", "-")
}

resource "netbox_prefix" "this" {
  for_each    = local.prefixes
  prefix      = each.value.prefix
  status      = try(each.value.status, "active")
  is_pool     = try(each.value.is_pool, false)
  role_id     = netbox_ipam_role.this[each.value.role].id
  site_id     = netbox_site.understairs.id
  description = each.value.description
  tags        = try(each.value.tags, [])
}

resource "netbox_ip_range" "dhcp_pool" {
  start_address = "192.168.20.90/24"
  end_address   = "192.168.20.180/24"
  status        = "active"
  role_id       = netbox_ipam_role.this["lan"].id
  description   = "RTR-01 DHCP pool `dhcp` (server `defconf`, lease 6h)"
}

# Ends at .254: .255 is the LAN broadcast address (platform PR #71 took it out
# of the pool).
resource "netbox_ip_range" "lb_pool" {
  start_address = "192.168.20.240/24"
  end_address   = "192.168.20.254/24"
  status        = "active"
  role_id       = netbox_ipam_role.this["load_balancer"].id
  description   = "Cilium LB IPAM pool homelab-pool, L2 announcements (policy default-policy)"
  tags          = [local.tag.kubernetes]
}
