#!/bin/bash
exec 9>/var/lock/libvirt-routing.lock
flock -w 60 9 || exit 1
echo 1 > /proc/sys/net/ipv4/ip_forward

for i in $(seq 1 30); do
  if [ -d /sys/class/net/virbr-hq ] && [ -d /sys/class/net/virbr-ben-coa ] && [ -d /sys/class/net/virbr-nube ] && [ -d /sys/class/net/virbr-ben-cor ]; then
    break
  fi
  sleep 1
done

nft -a list chain ip filter FORWARD 2>/dev/null \
  | grep -E 'virbr' \
  | awk '{for(i=1;i<=NF;i++) if($i=="handle") print $(i+1)}' \
  | while read h; do
      [ -n "$h" ] && nft delete rule ip filter FORWARD handle "$h" 2>/dev/null || true
    done

# Reglas de ruteo (HQ <-> COA <-> NUBE <-> COR)
nft insert rule ip filter FORWARD iifname "virbr-hq"       oifname "virbr-ben-coa" accept
nft insert rule ip filter FORWARD iifname "virbr-ben-coa"  oifname "virbr-hq"       accept
nft insert rule ip filter FORWARD iifname "virbr-hq"       oifname "virbr-nube"     accept
nft insert rule ip filter FORWARD iifname "virbr-nube"     oifname "virbr-hq"       accept
nft insert rule ip filter FORWARD iifname "virbr-ben-coa"  oifname "virbr-nube"     accept
nft insert rule ip filter FORWARD iifname "virbr-nube"     oifname "virbr-ben-coa"  accept
nft insert rule ip filter FORWARD iifname "virbr-hq"       oifname "virbr-ben-cor" accept
nft insert rule ip filter FORWARD iifname "virbr-ben-cor"  oifname "virbr-hq"       accept
nft insert rule ip filter FORWARD iifname "virbr-ben-coa"  oifname "virbr-ben-cor" accept
nft insert rule ip filter FORWARD iifname "virbr-ben-cor"  oifname "virbr-ben-coa" accept
nft insert rule ip filter FORWARD iifname "virbr-nube"     oifname "virbr-ben-cor" accept
nft insert rule ip filter FORWARD iifname "virbr-ben-cor"  oifname "virbr-nube"     accept
