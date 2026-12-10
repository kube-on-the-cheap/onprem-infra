# Remote Logging
#
# Ships the router's log to the Synology Log Center receiver on the NAS (BSD
# syslog over UDP 514), so events survive a reboot and can be correlated with
# SW-01, SW-02 and the APs, which forward to the same receiver.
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
