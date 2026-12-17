# HPLIP HP Deskjet 2510 Fix

A fix for HPLIP's `hp-uiscan` GUI not recognizing the HP Deskjet 2510 series scanner and displaying **"Device not connected"**.

This patch adds proper HP Deskjet 2510 support to HPLIP's scanner GUI and configures the device as a **Flatbed** scanner.

## Tested System

- **OS:** CachyOS
- **HPLIP:** 3.26.4
- **SANE:** 1.4.0
- **Python:** 3.14
- **Device:** HP Deskjet 2510 series
- **Connection:** USB

## Requirements

- Linux system with HPLIP installed.
- HPLIP `3.26.4` or a compatible version using the same `scandialog.py` structure.
- SANE installed and able to detect the scanner.
- Python 3.14 or a compatible Python version supported by the installed HPLIP package.
- `patch` utility.
- Fish shell.
- USB connection to the HP Deskjet 2510 series device.

The patch modifies HPLIP's system-wide `scandialog.py` file and therefore requires `sudo` privileges when applying the fix.

## Compatibility

This fix was developed and tested specifically for:

- HP Deskjet 2510 series
- CachyOS
- HPLIP 3.26.4
- SANE 1.4.0
- Python 3.14
- USB connection

Other HP Deskjet models may require different device mappings or scanner configuration and are not guaranteed to work with this patch.

## Problem

SANE correctly detected the scanner:

    scanimage -L

HPLIP's USB probe also detected the device:

    hp-probe -b usb

Scanning from the command line also worked successfully:

    hp-scan

However:

    hp-uiscan

did not recognize the device in the GUI and displayed:

> **Device not connected**

The problem was therefore specific to HPLIP's scanner GUI device recognition rather than the scanner, SANE, USB connection, or HPLIP command-line scanning functionality.

## Solution

The following changes were added to `scandialog.py` for the HP Deskjet 2510:

- Added `Deskjet_2510_series` to HPLIP's device discovery patterns.
- Added `Deskjet_2510_series -> 2510` device mapping.
- Added Flatbed scanner support.
- Set Flatbed as the default scanning source.
- Disabled the Multi-pick feature for the Deskjet 2510.

## Quick Start

Clone the repository:

    git clone https://github.com/dr20mouse/hplip-2510-patch.git

Enter the directory:

    cd hplip-2510-patch

Apply the fix:

    ./apply-2510-patch.fish

Then launch HP Scan:

    hp-uiscan

The HP Deskjet 2510 should now be detected and **Flatbed** should be selected as the scanning source.

## Patch

The main patch file is:

    deskjet-2510-hplip.patch

The patch was created from the difference between the original HPLIP `scandialog.py` and the working version with HP Deskjet 2510 support.

The patch has been tested with:

    patch --dry-run

The patch was also applied successfully to the original `scandialog.py`, followed by Python syntax validation.

## Applying the Patch

If an HPLIP update causes `hp-uiscan` to display:

> **Device not connected**

again, run:

    ./apply-2510-patch.fish

The script performs the following checks automatically:

1. Checks that the target `scandialog.py` file exists.
2. Performs a `dry-run` to verify that the patch can be safely applied.
3. Creates a timestamped backup of the current `scandialog.py`.
4. Applies the patch.
5. Runs a Python syntax check.
6. Verifies that HP Deskjet 2510 support was added.

If the patch is not compatible with the installed HPLIP version, the script stops **without modifying the file**.

## Restoring the Previous Version

If you need to undo the patch:

    ./restore-2510.fish

The restore script uses the most recent backup created by the patch installation script.

Before restoring the backup, the current `scandialog.py` is also backed up.

## Manual Patch

If required, the patch can also be applied manually:

    sudo patch /usr/share/hplip/ui5/scandialog.py \
        deskjet-2510-hplip.patch

After applying the patch, verify the Python syntax:

    sudo python -m py_compile \
        /usr/share/hplip/ui5/scandialog.py

## Testing

Launch HP Scan:

    hp-uiscan

The HP Deskjet 2510 should be detected and **Flatbed** should be selected under **Source**.

A successful installation should allow scanning directly from the HP Scan GUI.

## Troubleshooting

If the scanner appears in `lsusb` and `scanimage -L` but a scan fails at `sane_start` with an I/O error (SANE code 9), fully power-cycle the Deskjet 2510:

1. Turn the all-in-one off.
2. Disconnect its power cable for at least 30 seconds.
3. Reconnect power and turn it on.
4. Wait until it is ready, then retry a low-resolution flatbed scan.

On one CachyOS installation checked on 2026-12-17 with HPLIP 3.26.4 and SANE 1.4.0, the scanner was discoverable but a scan failed before the power cycle. Afterward, a 75 dpi flatbed `scanimage` scan completed successfully. The scan data was discarded after verification.

## Important

HPLIP updates may replace:

    /usr/share/hplip/ui5/scandialog.py

with a new version.

If the patch does not apply cleanly to a newer HPLIP version, **do not force the patch**.

The new `scandialog.py` should be inspected first and the patch should be updated if necessary.

The `apply-2510-patch.fish` script performs a `dry-run` before modifying the file and is designed to stop safely if the patch is incompatible with the installed HPLIP version.

## Repository

https://github.com/dr20mouse/hplip-2510-patch

## Release

Current release: **v1.0.0**

The `v1.0.0` release contains the first tested and working HP Deskjet 2510 HPLIP fix.

## Files

    hplip-2510-patch/
    ├── README.md
    ├── apply-2510-patch.fish
    ├── deskjet-2510-hplip.patch
    └── restore-2510.fish

## License

This project provides a patch and helper scripts for modifying the HPLIP scanner GUI configuration.

HPLIP itself is developed and distributed by HP.
