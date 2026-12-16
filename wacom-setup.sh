#!/bin/bash

# The last used settings are stored here as "<monitor> <rotation>"
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/wacom-setup/config"

# Parse arguments
RESTORE=false
case "$*" in
  "") ;;
  --restore) RESTORE=true ;;
  *)
    echo "Usage: $(basename "$0") [--restore]" >&2
    exit 1
    ;;
esac

if $RESTORE; then
  # Load the saved settings instead of showing the menus
  if ! read -r MONITOR_NAME ROTATE 2>/dev/null <"$CONFIG_FILE"; then
    echo "No saved settings found. Run wacom-setup without options first."
    exit 1
  fi
else
  # Get a list of connected monitors
  MONITORS=$(xrandr | grep ' connected' | awk '{print $1}')

  # Check if monitors exist
  if [ -z "$MONITORS" ]; then
    echo "No monitors found. Exiting."
    exit 1
  fi

  # Create a menu input for monitor selection
  MENU_ITEMS=()
  INDEX=1
  while read -r MONITOR; do
    MENU_ITEMS+=("$INDEX" "$MONITOR")
    ((INDEX++))
  done <<<"$MONITORS"

  # Use dialog to show a menu for monitor selection
  CHOICE=$(dialog --title "Select Monitor" --menu "Choose a monitor:" 15 50 10 "${MENU_ITEMS[@]}" --stdout)

  clear

  # Exit if no monitor was selected
  if [ -z "$CHOICE" ]; then
    echo "No monitor selected. Exiting."
    exit 1
  fi

  # Get the selected monitor name
  MONITOR_NAME=$(echo "$MONITORS" | sed -n "${CHOICE}p")
  echo "Selected monitor: $MONITOR_NAME"
fi

# Find a Wacom stylus device ID
WACOM_ID=$(xinput list | grep -i 'wacom.*stylus' | grep -o 'id=[0-9]\+' | cut -d= -f2 | head -n 1)

if [ -z "$WACOM_ID" ]; then
  echo "No Wacom stylus device found."
  exit 1
fi

echo "Found Wacom device ID: $WACOM_ID"

# Check if the selected monitor is connected
if ! xrandr | grep "^$MONITOR_NAME connected" >/dev/null; then
  echo "Monitor $MONITOR_NAME not connected."
  exit 2
fi

# Map the Wacom device to the selected monitor
if ! xinput map-to-output "$WACOM_ID" "$MONITOR_NAME"; then
  echo "Could not map the tablet to $MONITOR_NAME."
  exit 1
fi

echo "Mapped device ID $WACOM_ID to $MONITOR_NAME"

if ! $RESTORE; then
  # Select tablet rotation
  ROTATION=$(dialog --title "Wacom Tablet Rotation" \
    --menu "Choose the tablet rotation:" 15 50 4 \
    1 "Normal" \
    2 "Left (90° counterclockwise)" \
    3 "Right (90° clockwise)" \
    4 "Inverted (180°)" \
    --stdout)

  clear

  # Exit if no rotation was selected
  if [ -z "$ROTATION" ]; then
    echo "No rotation selected. Exiting."
    exit 1
  fi

  # Map the menu choice to an xsetwacom rotation value
  case "$ROTATION" in
    1) ROTATE="none" ;;
    2) ROTATE="ccw" ;;
    3) ROTATE="cw" ;;
    4) ROTATE="half" ;;
  esac
fi

# Apply rotation (rotates the tablet itself, so the monitor mapping above is kept)
if ! xsetwacom --set "$WACOM_ID" Rotate "$ROTATE"; then
  echo "Could not set the tablet rotation."
  exit 1
fi

echo "Wacom tablet rotation set to: $ROTATE"

# Remember the settings for --restore
if ! $RESTORE; then
  if mkdir -p "$(dirname "$CONFIG_FILE")" && echo "$MONITOR_NAME $ROTATE" >"$CONFIG_FILE"; then
    echo "Saved settings to $CONFIG_FILE"
  else
    echo "Could not save settings to $CONFIG_FILE."
    exit 1
  fi
fi

echo "Done!"
