<!-- BEGIN_TF_DOCS -->
# NetBox

Source of truth for the understairs homelab inventory in NetBox
(`https://netbox.homelab.blacksd.dev`). Everything in NetBox is managed here:
do not edit objects in the UI, the next plan reverts them.

Scope: the site and its locations, the understairs rack, manufacturers, device
types and roles, platforms, tags, devices with their interfaces, ports and
cables (data and power), prefixes, IP ranges, and the known IP and MAC
addresses.

The repo is public. The site name and address, the locations and every
description or label that names a room or a person come from the SOPS file
`config/understairs/netbox/site.sops.yaml` (see the inputs below); the code
holds only generic text. Edit it with `sops edit`.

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
| [netbox_cable.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/cable) | resource |
| [netbox_device.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device) | resource |
| [netbox_device_bay.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_bay) | resource |
| [netbox_device_front_port.pp_01](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_front_port) | resource |
| [netbox_device_front_port.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_front_port) | resource |
| [netbox_device_interface.bridge](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_interface) | resource |
| [netbox_device_interface.port](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_interface) | resource |
| [netbox_device_interface_primary_mac_address.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_interface_primary_mac_address) | resource |
| [netbox_device_power_outlet.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_power_outlet) | resource |
| [netbox_device_power_port.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_power_port) | resource |
| [netbox_device_rear_port.pp_01](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_rear_port) | resource |
| [netbox_device_rear_port.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_rear_port) | resource |
| [netbox_device_role.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_role) | resource |
| [netbox_device_type.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/device_type) | resource |
| [netbox_ip_address.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ip_address) | resource |
| [netbox_ip_range.dhcp_pool](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ip_range) | resource |
| [netbox_ip_range.lb_pool](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ip_range) | resource |
| [netbox_ipam_role.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/ipam_role) | resource |
| [netbox_location.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/location) | resource |
| [netbox_mac_address.interface](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/mac_address) | resource |
| [netbox_mac_address.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/mac_address) | resource |
| [netbox_manufacturer.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/manufacturer) | resource |
| [netbox_platform.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/platform) | resource |
| [netbox_prefix.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/prefix) | resource |
| [netbox_primary_ip.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/primary_ip) | resource |
| [netbox_rack.understairs](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/rack) | resource |
| [netbox_site.this](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/site) | resource |
| [netbox_tag.dhcp_static_lease](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/tag) | resource |
| [netbox_tag.kubernetes](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/tag) | resource |
| [netbox_tag.unverified](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs/resources/tag) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_site"></a> [site](#input\_site) | The NetBox site (the home). | <pre>object({<br/>    name             = string<br/>    description      = optional(string)<br/>    physical_address = optional(string)<br/>    latitude         = optional(number)<br/>    longitude        = optional(number)<br/>  })</pre> | n/a | yes |
| <a name="input_descriptions"></a> [descriptions](#input\_descriptions) | Descriptions that name rooms or people. They override the generic ones in code. Keys: device keys, "<device>/<interface>" and cable keys. | <pre>object({<br/>    devices    = optional(map(string), {})<br/>    interfaces = optional(map(string), {})<br/>    cables     = optional(map(string), {})<br/>  })</pre> | `{}` | no |
| <a name="input_device_locations"></a> [device\_locations](#input\_device\_locations) | Key in `locations` per unracked device, keyed by device key (devices.tf). | `map(string)` | `{}` | no |
| <a name="input_locations"></a> [locations](#input\_locations) | Locations (floors) of the site, keyed by slug. | <pre>map(object({<br/>    name        = string<br/>    description = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_patch_panel_labels"></a> [patch\_panel\_labels](#input\_patch\_panel\_labels) | PP-01 port labels (the rooms each in-wall run goes to), keyed by port number. | `map(string)` | `{}` | no |
| <a name="input_rack_location"></a> [rack\_location](#input\_rack\_location) | Key in `locations` of the understairs rack. Racked devices inherit it. | `string` | `null` | no |
<!-- END_TF_DOCS -->