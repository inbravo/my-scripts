#!/usr/bin/env bash
# Control GlobalProtect VPN via launchctl
GP_AGENTS=(
  "/Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist"
  "/Library/LaunchAgents/com.paloaltonetworks.gp.pangps.plist"
)
GP_DAEMON="/Library/LaunchDaemons/com.paloaltonetworks.gp.pangpsd.plist"

GP_AGENT_LABELS=(
  "com.paloaltonetworks.gp.pangpa"
  "com.paloaltonetworks.gp.pangps"
)
GP_DAEMON_LABEL="com.paloaltonetworks.gp.pangpsd"

# Real gateway from DHCP packet — GP cannot modify this
dhcp_gateway() {
  ipconfig getpacket en0 2>/dev/null \
    | awk -F'[{}]' '/router.*ip_mult/{print $2}' \
    | tr -d ' '
}

case "$1" in
  start)
    local_uid=$(id -u)
    # Re-enable before starting (undoes stop's disable)
    for label in "${GP_AGENT_LABELS[@]}"; do
      launchctl enable "gui/$local_uid/$label" 2>/dev/null
    done
    sudo launchctl enable "system/$GP_DAEMON_LABEL" 2>/dev/null
    # Bootstrap (modern) with load fallback
    sudo launchctl bootstrap system "$GP_DAEMON" 2>/dev/null || sudo launchctl load "$GP_DAEMON"
    for p in "${GP_AGENTS[@]}"; do
      launchctl bootstrap "gui/$local_uid" "$p" 2>/dev/null || launchctl load "$p"
    done
    echo "GlobalProtect started."
    ;;
  stop)
    local_uid=$(id -u)
    PHYS_GW=$(dhcp_gateway)

    # disable tells launchd never to respawn — bootout alone is not enough
    for label in "${GP_AGENT_LABELS[@]}"; do
      launchctl disable "gui/$local_uid/$label" 2>/dev/null
    done
    sudo launchctl disable "system/$GP_DAEMON_LABEL" 2>/dev/null

    # bootout stops them now
    for p in "${GP_AGENTS[@]}"; do
      launchctl bootout "gui/$local_uid" "$p" 2>/dev/null || launchctl unload "$p" 2>/dev/null
    done
    sudo launchctl bootout system "$GP_DAEMON" 2>/dev/null || sudo launchctl unload "$GP_DAEMON" 2>/dev/null

    # Kill any surviving processes
    sudo pkill -f GlobalProtect 2>/dev/null
    sudo pkill -f PanGPA 2>/dev/null
    sudo pkill -f PanGPS 2>/dev/null
    sudo pkill -f PanGPSD 2>/dev/null

    # Bring GP tunnel interface down if still up
    sudo ifconfig utun0 down 2>/dev/null

    sleep 2

    # Restore default route and DNS
    sudo route delete default 2>/dev/null
    sudo route delete default 2>/dev/null
    [ -n "$PHYS_GW" ] && sudo route add default "$PHYS_GW"
    # Replace GP's global DNS override with public DNS (set, not remove — remove leaves no global resolver)
    sudo scutil <<'SCUTIL'
d.init
d.add ServerAddresses * 8.8.8.8 8.8.4.4
d.add SearchOrder 50000
set State:/Network/Global/DNS
SCUTIL
    sudo dscacheutil -flushcache 2>/dev/null
    sudo killall -HUP mDNSResponder 2>/dev/null

    sleep 2  # allow route to propagate before verifying
    ping -c 1 -t 3 8.8.8.8 &>/dev/null \
      && echo "GlobalProtect stopped. Internet restored. (gw: $PHYS_GW)" \
      || echo "GlobalProtect stopped. Internet broken — run: vpn-fix"
    ;;
  fix)
    PHYS_GW=$(dhcp_gateway)
    sudo route delete default 2>/dev/null
    sudo route delete default 2>/dev/null
    [ -n "$PHYS_GW" ] && sudo route add default "$PHYS_GW"
    sudo scutil <<'SCUTIL'
d.init
d.add ServerAddresses * 8.8.8.8 8.8.4.4
d.add SearchOrder 50000
set State:/Network/Global/DNS
SCUTIL
    sudo dscacheutil -flushcache 2>/dev/null
    sudo killall -HUP mDNSResponder 2>/dev/null
    ping -c 1 -t 3 8.8.8.8 &>/dev/null \
      && echo "Internet restored. (gw: $PHYS_GW)" \
      || echo "Still broken. DHCP gateway: ${PHYS_GW:-not found}"
    ;;
  status)
    launchctl list | grep -i "pangp" && echo "(services still registered)" || echo "Agent: stopped"
    echo "DHCP gateway: $(dhcp_gateway)"
    ;;
  *)
    echo "Usage: $0 {start|stop|fix|status}"
    exit 1
    ;;
esac
