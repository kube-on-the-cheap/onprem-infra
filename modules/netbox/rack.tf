# The understairs rack: Digitus DN1909U66B, 19", 9U wall cabinet. Units are
# labelled RU1 at the top to RU9 at the bottom (desc_units).
#
# Layout (front, recorded 2026-12-20 from the user):
#   RU1    PP-01 patch panel
#   RU2    RS01 (52Pi 1U mount): pi1 in the left bay, homeassistant in the right
#   RU3    RTR-01 (rack ears)
#   RU4    SW-01
#   RU5-7  empty
#   RU8-9  SHELF-01, carrying NAS and minipc1 (in the rack, no position)
# Rear: PDU-01 (8-outlet strip) at RU9. INJ-01 sits in the rack without a
# position. UPS-01 is a tower on the floor next to the rack.
resource "netbox_rack" "understairs" {
  name        = "understairs"
  site_id     = netbox_site.this.id
  location_id = try(netbox_location.this[var.rack_location].id, null)
  status      = "active"
  form_factor = "wall-cabinet"
  width       = 19
  u_height    = 9
  desc_units  = true
  description = "Digitus DN1909U66B, 19\" 9U wall cabinet"
}

resource "netbox_device_bay" "this" {
  for_each            = local.device_bays
  device_id           = netbox_device.this[each.value.device].id
  name                = each.value.name
  installed_device_id = netbox_device.this[each.value.child].id
}
