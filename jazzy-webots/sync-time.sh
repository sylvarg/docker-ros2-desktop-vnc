#!/usr/bin/env bash
set -euo pipefail

if [[ "${NTP_SERVERS:-}" == off ]]; then
    printf '[time-sync] Time synchronisation disabled.\n'
    exit 0
fi

read -r -a servers <<< "${NTP_SERVERS:-time.cloudflare.com ntp.ubuntu.com}"
for server in "${servers[@]}"; do
    if [[ ! "$server" =~ ^[a-zA-Z0-9:][a-zA-Z0-9.:-]*$ ]]; then
        printf '[time-sync] Invalid NTP server: %s\n' "$server" >&2
        continue
    fi

    printf '[time-sync] Trying %s.\n' "$server"
    if chronyd -n -q -t 6 -u root \
        'pidfile /run/chronyd.pid' 'port 0' 'cmdport 0' 'bindcmdaddress /' \
        "server $server iburst maxsamples 1"; then
        printf '[time-sync] Clock synchronised via %s.\n' "$server"
        exit 0
    fi
done

printf '[time-sync] Synchronisation failed. Starting with the current system clock.\n' >&2
