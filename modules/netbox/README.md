# netbox

<!-- BEGIN_TF_DOCS -->
# NetBox

Source of truth for the understairs homelab inventory in NetBox
(`https://netbox.homelab.blacksd.dev`). Everything in NetBox is managed here:
do not edit objects in the UI, the next plan reverts them.

Current scope: site, manufacturers, device and IPAM roles, platforms, tags,
prefixes, the DHCP range, and the known IP and MAC addresses. Devices,
interfaces and cables come next; they will link the IP and MAC addresses to
interfaces.

Authentication uses the API token of the NetBox user `terraform` (object
permission `terraform-rw`: view/add/change/delete on dcim, ipam, extras,
tenancy, virtualization and wireless; no access to users or core).

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_netbox"></a> [netbox](#requirement\_netbox) | ~> 6.0.1 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_netbox"></a> [netbox](#provider\_netbox) | 6.0.1 |

## Resources

| Name | Type |
|------|------|
| [netbox_device_role.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_role) | resource |
| [netbox_ip_address.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ip_address) | resource |
| [netbox_ip_range.dhcp_pool](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ip_range) | resource |
| [netbox_ip_range.lb_pool](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ip_range) | resource |
| [netbox_ipam_role.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ipam_role) | resource |
| [netbox_mac_address.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/mac_address) | resource |
| [netbox_manufacturer.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/manufacturer) | resource |
| [netbox_platform.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/platform) | resource |
| [netbox_prefix.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/prefix) | resource |
| [netbox_site.understairs](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/site) | resource |
| [netbox_tag.dhcp_static_lease](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/tag) | resource |
| [netbox_tag.kubernetes](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/tag) | resource |
| [netbox_tag.unverified](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/tag) | resource |
<!-- END_TF_DOCS -->
