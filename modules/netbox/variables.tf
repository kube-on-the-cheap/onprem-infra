# Everything that would locate the home or name the people in it comes from
# config/understairs/netbox/site.sops.yaml (terragrunt inputs), not from this
# public repo. Code keeps only generic descriptions and keys.

variable "site" {
  description = "The NetBox site (the home)."
  type = object({
    name             = string
    description      = optional(string)
    physical_address = optional(string)
    latitude         = optional(number)
    longitude        = optional(number)
  })
}

variable "locations" {
  description = "Locations (floors) of the site, keyed by slug."
  type = map(object({
    name        = string
    description = optional(string)
  }))
  default = {}
}

variable "rack_location" {
  description = "Key in `locations` of the understairs rack. Racked devices inherit it."
  type        = string
  default     = null
}

variable "device_locations" {
  description = "Key in `locations` per unracked device, keyed by device key (devices.tf)."
  type        = map(string)
  default     = {}
}

variable "descriptions" {
  description = "Descriptions that name rooms or people. They override the generic ones in code. Keys: device keys, \"<device>/<interface>\" and cable keys."
  type = object({
    devices    = optional(map(string), {})
    interfaces = optional(map(string), {})
    cables     = optional(map(string), {})
  })
  default = {}
}

variable "patch_panel_labels" {
  description = "PP-01 port labels (the rooms each in-wall run goes to), keyed by port number."
  type        = map(string)
  default     = {}
}
