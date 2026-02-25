# M5 Hardware Power Mode Sync

Synchronizes KDE Power Profiles with the hardware toggle/firmware power mode settings on BOSGAME M5 devices.

## What it does

- **Software → Hardware**: When you change power profiles in KDE (Power Saver/Balanced/Performance), the firmware power mode is switched
- **Hardware → Software**: When you toggle the power mode using the physical switch on the M5, KDE power profile is updated
- Displays KDE OSD notifications on mode changes

## Installation

```bash
# Clone and install
git clone https://github.com/tsteffek/M5-Hardware-Power-Mode-Sync.git
cd M5-Hardware-Power-Mode-Sync
sudo make install
sudo make enable
```

## Usage

The service runs automatically in the background. Manage it with:

```bash
sudo make restart   # Restart the service
sudo make status    # Check service status
sudo make disable   # Disable the service
```

## Uninstall

```bash
sudo make uninstall
```

## Requirements

- KDE Plasma
- `power-profiles-daemon` (usually preinstalled on KDE Plasma)
- `systemd` (for `busctl` — standard on virtually all Linux distributions)
- `glib2` (for `gdbus` — typically already installed as a KDE dependency)
- [ec-su_axb35-linux](https://github.com/cmetz/ec-su_axb35-linux) kernel module for EC support (provides `/sys/class/ec_su_axb35/apu/power_mode`)
