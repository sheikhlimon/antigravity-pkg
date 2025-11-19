# Antigravity Package

This is an Arch Linux package for the antigravity application.

## Features

- Auto-update functionality
- Proper desktop integration with desktop entry and icons
- Shell completions for bash and zsh
- Complete dependency management

## Auto-Update Setup

The package includes an auto-update script to help keep the antigravity package up-to-date.

### Update Script

The `update_antigravity.sh` script can:

1. Check for new versions of antigravity
2. Update the PKGBUILD with new version information
3. Update checksums
4. Increment the package release number

### Basic Usage

To manually check for updates and update the PKGBUILD:
```bash
./update_antigravity.sh
```

To just check for updates without making changes:
```bash
./update_antigravity.sh --check-only
```

### Automatic Updates

To set up automatic weekly checks for updates using systemd:

```bash
sudo ./update_antigravity.sh --setup-auto
```

This will:
- Copy the update script to `/usr/local/bin`
- Create systemd service and timer files
- Enable and start the timer to run weekly checks

To check the status of the timer:
```bash
systemctl status antigravity-update.timer
```

To disable automatic checks:
```bash
sudo systemctl disable antigravity-update.timer
```

### Using Makefile

A Makefile is provided for convenience:

- `make check-update` - Check for updates
- `make update` - Run full update process
- `make build` - Build the package
- `make install` - Build and install the package
- `make clean` - Clean up build files (src/, pkg/, and package files)

### Building and Installing the Package

After updating, you can build and install the package using:
```bash
makepkg -si
```

This will build the package and install it using pacman.

To build only:
```bash
makepkg -f
```

To install the built package:
```bash
sudo pacman -U antigravity-*.pkg.tar.zst
```

### Notes

- The script attempts to automatically find new versions of the antigravity application
- It increments the pkgrel value with each update
- Checksums are automatically updated when new versions are found
- The download URL format for antigravity appears to be version-specific with build numbers
- The package includes proper dependencies and desktop integration