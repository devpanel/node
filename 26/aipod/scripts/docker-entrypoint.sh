#!/bin/bash
# Turn on bash's job control
set -m

# --- Tailscale ---
if [[ "$TS_ENABLE" != "no" ]]; then
    sudo mkdir -p /var/run/tailscale /var/lib/tailscale
    sudo tailscaled --tun=userspace-networking \
        --socket=/var/run/tailscale/tailscaled.sock \
        --state=/var/lib/tailscale/tailscaled.state &
    sleep 1
    if [ -n "$TS_AUTHKEY" ]; then
        HOSTNAME="${TS_HOSTNAME:-devpanel-node26}"
        sudo tailscale up --authkey="$TS_AUTHKEY" --hostname="$HOSTNAME" ${TS_EXTRA_ARGS:-}
    fi
fi

# --- Traycer host (foreground supervisor, no systemd in container) ---
if [[ "${TRAYCER_ENABLE:-no}" == "yes" ]]; then
    traycer host start >> /tmp/traycer-host.log 2>&1 &
fi

# --- Custom packages ---
[ -f "$APP_ROOT/.devpanel/custom_package_installer.sh" ] && /bin/bash $APP_ROOT/.devpanel/custom_package_installer.sh >> /tmp/custom_package_installer.log

# --- code-server ---
if [[ "$CODES_ENABLE" == "yes" ]]; then
if [[ "$CODES_AUTH" == "yes" ]]; then
sudo -u www -E -- code-server --port $CODES_PORT --host 0.0.0.0 $CODES_WORKING_DIR --user-data-dir=$CODES_USER_DATA_DIR &
else
sudo -u www -E -- code-server --auth none --port $CODES_PORT --host 0.0.0.0 $CODES_WORKING_DIR --user-data-dir=$CODES_USER_DATA_DIR &
fi
fi

# --- App command ---
if [ -z "$DP_APP_CMD" ]; then
  echo "❌ DP_APP_CMD is not set. Exiting."
  exit 1
fi

echo "🚀 Running: $DP_APP_CMD"
cd $WEB_ROOT
eval "$DP_APP_CMD"
