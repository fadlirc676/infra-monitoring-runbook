#!/usr/bin/env bash
# Cek cepat kondisi server saat ada insiden. Keluar dengan kode 1 bila ada yang kritis.
set -uo pipefail
CRIT=0
warn() { printf '\e[33m[WARN]\e[0m %s\n' "$1"; }
bad()  { printf '\e[31m[CRIT]\e[0m %s\n' "$1"; CRIT=1; }
ok()   { printf '\e[32m[ OK ]\e[0m %s\n' "$1"; }

load=$(cut -d' ' -f1 /proc/loadavg); cores=$(nproc)
awk -v l="$load" -v c="$cores" 'BEGIN{exit !(l>c)}' && warn "load $load > $cores core" || ok "load $load / $cores core"

mem=$(free | awk '/Mem:/{printf "%d", (1-$7/$2)*100}')
(( mem > 90 )) && bad "RAM $mem%" || ok "RAM $mem%"

while read -r use mnt; do
  p=${use%\%}
  if (( p > 90 )); then bad "disk $mnt $use"; elif (( p > 80 )); then warn "disk $mnt $use"; else ok "disk $mnt $use"; fi
done < <(df -P -x tmpfs -x devtmpfs -x overlay | awk 'NR>1{print $5, $6}')

for svc in ${SERVICES:-nginx docker sshd}; do
  if systemctl list-unit-files "$svc.service" &>/dev/null && systemctl cat "$svc" &>/dev/null; then
    systemctl is-active --quiet "$svc" && ok "service $svc aktif" || bad "service $svc MATI"
  fi
done

for url in ${URLS:-}; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$url")
  [[ "$code" =~ ^2|^3 ]] && ok "$url → $code" || bad "$url → $code"
done
exit $CRIT
