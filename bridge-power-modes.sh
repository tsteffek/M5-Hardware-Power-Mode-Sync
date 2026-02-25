#!/bin/bash

EC_PATH="/sys/class/ec_su_axb35/apu/power_mode"
LAST_STATE=$(cat "$EC_PATH" | tr -d '[:space:]')
IGNORE_FLAG="/tmp/hw-power-sync-ignore"

# Get the active user's D-Bus session
USER_NAME=$(who | awk '{print $1}' | head -n1)
USER_ID=$(id -u "$USER_NAME")

# --- Function: SW -> HW ---
monitor_dbus() {
    dbus-monitor --system "type='signal',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged',arg0='net.hadess.PowerProfiles'" | \
    while read -r line; do
        if echo "$line" | grep -q "ActiveProfile"; then
            PROFILE=$(busctl get-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile | cut -d'"' -f2)
            case "$PROFILE" in
                "power-saver") local NEW_HW="quiet" ;;
                "balanced")    local NEW_HW="balanced" ;;
                "performance") local NEW_HW="performance" ;;
            esac

            if [ "$NEW_HW" != "$(cat "$EC_PATH" | tr -d '[:space:]')" ]; then
                touch "$IGNORE_FLAG"  # Mark that software initiated this change
                echo "$NEW_HW" > "$EC_PATH"
            fi
        fi
    done
}

monitor_dbus &

# --- HW -> SW: Polling ---
while true; do
    CURRENT_STATE=$(cat "$EC_PATH" | tr -d '[:space:]')

    if [ "$CURRENT_STATE" != "$LAST_STATE" ]; then
        # Only update software profile if change wasn't initiated by software
        if [ ! -f "$IGNORE_FLAG" ]; then
            local PROFILE=""
            case "$CURRENT_STATE" in
                "quiet")       PROFILE="power-saver" ;;
                "balanced")    PROFILE="balanced" ;;
                "performance") PROFILE="performance" ;;
            esac

            # Set profile via KDE API
            sudo -u "$USER_NAME" DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/"$USER_ID"/bus \
                gdbus call --session --dest org.kde.org_kde_powerdevil \
                --object-path /org/kde/Solid/PowerManagement/Actions/PowerProfile \
                --method org.kde.Solid.PowerManagement.Actions.PowerProfile.setProfile "$PROFILE"

            # Trigger native KDE OSD
            sudo -u "$USER_NAME" DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/"$USER_ID"/bus \
                gdbus call --session --dest org.kde.plasmashell \
                --object-path /org/kde/osdService \
                --method org.kde.osdService.powerProfileChanged "$PROFILE"
        else
            rm -f "$IGNORE_FLAG"
        fi

        LAST_STATE="$CURRENT_STATE"
    fi
    sleep 1
done
