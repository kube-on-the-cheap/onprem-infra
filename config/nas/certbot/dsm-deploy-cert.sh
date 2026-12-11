#!/bin/bash
# Import the certbot wildcard into DSM's certificate store when it changed.
#
# Runs as root from DSM Task Scheduler (daily). Exits non-zero on any failure,
# so "send run details only when the script terminates abnormally" alerts.
#
# - Fails if the certbot certificate expires within MIN_DAYS (certbot is not
#   renewing), even when DSM is already up to date.
# - Compares serials first; when DSM already has this certificate it changes
#   nothing and creates no login.
# - Imports through DSM's Web API (SYNO.Core.Certificate import), the same calls
#   as acme.sh's synology_dsm deploy hook, with a temporary admin account that
#   is deleted on exit. Re-importing with the existing certificate id keeps
#   every service assignment (reverse proxy entries, DSM itself).
#
# First run: there is no DSM certificate with DESC yet, so the script creates
# it; assign it once in Control Panel > Security > Certificate > Settings.
set -euo pipefail

LIVE=/volume3/containers/certbot/etc/live/homelab.blacksd.dev
DESC="homelab.blacksd.dev wildcard (certbot)"
MIN_DAYS=21
DSM_URL=http://localhost:5000
ARCHIVE=/usr/syno/etc/certificate/_archive
TMP_USER=sc-certdeploy-tmp

SYNO_BIN=/usr/syno/sbin
PATH="$PATH:/usr/syno/bin:/usr/syno/sbin"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*"; }
die() { log "ERROR: $*"; exit 1; }

[ "$(id -u)" -eq 0 ] || die "must run as root"
for f in cert.pem chain.pem privkey.pem; do
  [ -r "$LIVE/$f" ] || die "missing $LIVE/$f (has certbot issued yet?)"
done

openssl x509 -in "$LIVE/cert.pem" -noout -checkend $((MIN_DAYS * 86400)) >/dev/null \
  || die "certbot certificate expires within $MIN_DAYS days: $(openssl x509 -in "$LIVE/cert.pem" -noout -enddate) - check the certbot container"

new_serial=$(openssl x509 -in "$LIVE/cert.pem" -noout -serial | cut -d= -f2)

# Fast path: read-only look at DSM's index to see whether this serial is installed.
if [ -r "$ARCHIVE/INFO" ]; then
  cur_id=$(jq -r --arg d "$DESC" 'to_entries[] | select(.value.desc == $d) | .key' "$ARCHIVE/INFO" | head -1)
  if [ -n "$cur_id" ] && [ -r "$ARCHIVE/$cur_id/cert.pem" ]; then
    cur_serial=$(openssl x509 -in "$ARCHIVE/$cur_id/cert.pem" -noout -serial | cut -d= -f2)
    if [ "$cur_serial" = "$new_serial" ]; then
      log "DSM already has serial $new_serial (id $cur_id); nothing to do"
      exit 0
    fi
  fi
fi

log "importing serial $new_serial into DSM"

# --- temporary admin, removed on exit ------------------------------------------
otp_prev=""
sid=""
cleanup() {
  if [ -n "$sid" ]; then
    curl -fsS -o /dev/null "$DSM_URL/webapi/entry.cgi?api=SYNO.API.Auth&version=6&method=logout&_sid=$sid" || true
  fi
  "$SYNO_BIN/synouser" --del "$TMP_USER" >/dev/null 2>&1 || true
  if [ -n "$otp_prev" ]; then
    synosetkeyvalue /etc/synoinfo.conf otp_enforce_option "$otp_prev"
  fi
}
trap cleanup EXIT

pass=$(head -c 64 /dev/urandom | tr -dc 'A-Za-z0-9' | head -c 24)
"$SYNO_BIN/synouser" --del "$TMP_USER" >/dev/null 2>&1 || true
"$SYNO_BIN/synouser" --add "$TMP_USER" "$pass" "" 0 "" 0 >/dev/null
"$SYNO_BIN/synogroup" --memberadd administrators "$TMP_USER" >/dev/null

# Enforced 2FA would block the temp account; lift it for the login only.
otp_opt=$(synogetkeyvalue /etc/synoinfo.conf otp_enforce_option || true)
if [ -n "$otp_opt" ] && [ "$otp_opt" != "none" ]; then
  otp_prev=$otp_opt
  synosetkeyvalue /etc/synoinfo.conf otp_enforce_option none
fi

login=$(curl -fsS --get "$DSM_URL/webapi/entry.cgi" \
  --data-urlencode "api=SYNO.API.Auth" --data-urlencode "version=6" \
  --data-urlencode "method=login" --data-urlencode "format=sid" \
  --data-urlencode "enable_syno_token=yes" \
  --data-urlencode "account=$TMP_USER" --data-urlencode "passwd=$pass")

if [ -n "$otp_prev" ]; then
  synosetkeyvalue /etc/synoinfo.conf otp_enforce_option "$otp_prev"
  otp_prev=""
fi

[ "$(jq -r '.success' <<<"$login")" = "true" ] || die "DSM login failed: $(jq -c '.error' <<<"$login")"
sid=$(jq -r '.data.sid' <<<"$login")
token=$(jq -r '.data.synotoken' <<<"$login")

list=$(curl -fsS "$DSM_URL/webapi/entry.cgi" -H "X-SYNO-TOKEN: $token" \
  --data "api=SYNO.Core.Certificate.CRT&method=list&version=1&_sid=$sid")
[ "$(jq -r '.success' <<<"$list")" = "true" ] || die "certificate list failed: $(jq -c '.error' <<<"$list")"

id=$(jq -r --arg d "$DESC" '.data.certificates[] | select(.desc == $d) | .id' <<<"$list" | head -1)
is_default=$(jq -r --arg d "$DESC" '.data.certificates[] | select(.desc == $d) | .is_default' <<<"$list" | head -1)

args=(-F "key=@$LIVE/privkey.pem" -F "cert=@$LIVE/cert.pem" -F "inter_cert=@$LIVE/chain.pem"
      -F "id=${id:-}" -F "desc=$DESC")
[ "$is_default" = "true" ] && args+=(-F "as_default=true")

resp=$(curl -fsS -H "X-SYNO-TOKEN: $token" "${args[@]}" \
  "$DSM_URL/webapi/entry.cgi?api=SYNO.Core.Certificate&method=import&version=1&SynoToken=$token&_sid=$sid")
[ "$(jq -r '.success' <<<"$resp")" = "true" ] || die "import failed: $(jq -c '.error' <<<"$resp")"

new_id=$(jq -r '.data.id // empty' <<<"$resp")
log "imported serial $new_serial as id ${new_id:-$id}; restart_httpd=$(jq -r '.data.restart_httpd // false' <<<"$resp")"
[ -n "$id" ] || log "first import: assign '$DESC' in Control Panel > Security > Certificate > Settings"
