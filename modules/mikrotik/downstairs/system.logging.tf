# Remote Logging
#
# Ships the switch's log to the Synology Log Center receiver on the NAS (BSD
# syslog over UDP 514), alongside RTR-01, SW-01 and the APs.
# Requires RouterOS 7.18+ for remote-log-format and remote-protocol.
resource "routeros_system_logging_action" "nas" {
  name               = "nas"
  target             = "remote"
  remote             = "192.168.20.15"
  remote_port        = 514
  remote_protocol    = "udp"
  remote_log_format  = "syslog"
  syslog_time_format = "bsd-syslog"
}

resource "routeros_system_logging" "nas" {
  for_each = toset(["info", "warning", "error", "critical"])

  action = routeros_system_logging_action.nas.name
  topics = [each.key]
}
