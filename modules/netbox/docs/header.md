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
