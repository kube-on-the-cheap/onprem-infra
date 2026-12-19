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
