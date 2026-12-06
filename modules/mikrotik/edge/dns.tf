# The router does not serve DNS. Its own lookups go to the internal resolver
# (Technitium), so nothing on the LAN, router included, sends DNS to the WAN
# except the resolver itself.
resource "routeros_ip_dns" "dns" {
  allow_remote_requests = false
  servers               = ["192.168.20.200"]
}
