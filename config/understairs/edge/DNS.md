# DNS Resolution Control

All LAN clients receive `192.168.20.200` (Technitium) as their DNS server via DHCP.
The edge router does not serve DNS (`allow_remote_requests = false`), ignores the
ISP's resolvers (`use_peer_dns = false`), and sends its own lookups to Technitium.
Technitium is the only host allowed to reach upstream resolvers.

## Resolution chain

```
LAN clients, router --> Technitium (192.168.20.200) --> upstream
```

## Enforcement layers

### 1. Forced DNS (MikroTik firewall)

All outbound DNS traffic (UDP/TCP port 53) from the LAN is dropped at the edge,
except from Technitium (`192.168.20.200`), which is accepted ahead of every DNS
drop rule. This prevents clients from using alternative resolvers.

- Source: `modules/mikrotik/edge/firewall.forward.tf`

### 2. Encrypted DNS blocking (MikroTik firewall)

Alternative DNS protocols are blocked outbound via firewall rules:

- **DoH (DNS-over-HTTPS)**: SNI-based blocking of known DoH provider hostnames on port 443
- **DoT (DNS-over-TLS)**: TCP port 853 dropped
- **DoQ (DNS-over-QUIC)**: UDP port 853 dropped

- Source: `modules/mikrotik/edge/firewall.forward.tf`

### 3. DoH provider blacklist

Not implemented at the DNS layer. Known DoH provider domains can be blocked in
Technitium (blocklist) to complement the SNI-based filtering above.
