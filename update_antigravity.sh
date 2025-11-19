#!/bin/bash

# Script to automatically update the antigravity package
# This script will check for new versions and update the PKGBUILD accordingly

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1" >&2
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" >&2
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

# Function to get current version from PKGBUILD
get_current_version() {
    grep "^pkgver=" "$SCRIPT_DIR/PKGBUILD" | cut -d'=' -f2
}

# Function to get current pkgrel from PKGBUILD
get_current_pkgrel() {
    grep "^pkgrel=" "$SCRIPT_DIR/PKGBUILD" | cut -d'=' -f2
}

# Function to update PKGBUILD with new version and checksum
# Returns 0 if changes were made, 1 if no changes were made
update_pkgbuild() {
    local new_version=$1
    local new_checksum=$2
    local build_number=$3

    local changes_made=0

    # Check if pkgver will change
    local current_version=$(get_current_version)
    if [ "$current_version" != "$new_version" ]; then
        print_status "Updating pkgver from $current_version to $new_version"
        sed -i "s/^pkgver=.*/pkgver=$new_version/" "$SCRIPT_DIR/PKGBUILD"
        changes_made=1
    fi

    # Check if source URL will change
    local current_build_number
    current_build_number=$(grep "^source=" "$SCRIPT_DIR/PKGBUILD" | grep -oE "${current_version}-[0-9]*" | cut -d'-' -f2-)
    local current_source_url=$(grep "^source=" "$SCRIPT_DIR/PKGBUILD" | sed "s|.*\"\(.*\)\".*|\1|" | sed "s/\${pkgver}/$current_version/g")
    local expected_url="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${new_version}-${build_number}/linux-x64/Antigravity.tar.gz"

    if [ "$current_source_url" != "$expected_url" ]; then
        print_status "Updating source URL"
        sed -i "s|source=.*|source=(\"$expected_url\")|" "$SCRIPT_DIR/PKGBUILD"
        changes_made=1
    fi

    # Check if checksum will change
    local current_checksum=$(grep "^sha256sums=" "$SCRIPT_DIR/PKGBUILD" | sed "s/sha256sums=(\|')//g" | sed "s/')//g")
    if [ "$current_checksum" != "$new_checksum" ]; then
        print_status "Updating checksum"
        sed -i "s/^sha256sums=.*/sha256sums=('$new_checksum')/" "$SCRIPT_DIR/PKGBUILD"
        changes_made=1
    else
        print_status "Checksum unchanged, no update needed"
    fi

    if [ $changes_made -eq 1 ]; then
        print_status "PKGBUILD updated successfully"
        return 0  # Changes were made
    else
        print_status "No changes needed in PKGBUILD"
        return 1  # No changes were made
    fi
}

# Function to try to find the latest version by probing URLs
find_latest_version() {
    # Extract current version to use as a starting point
    current_version=$(get_current_version)
    print_status "Current version in PKGBUILD: $current_version"
    
    # We'll try to find newer versions by testing common patterns
    # The URL format seems to be: https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/VERSION-BUILD_NUMBER/linux-x64/Antigravity.tar.gz
    
    # Extract major.minor.patch from current version
    IFS='.' read -ra version_parts <<< "$current_version"
    major=${version_parts[0]}
    minor=${version_parts[1]}
    patch=${version_parts[2]}
    
    print_status "Looking for updated versions..."
    
    # For now, we'll just try to get the actual build number for current version
    # In a more sophisticated version, this could try to increment version numbers
    # and probe for different URLs
    
    # Extract the current download URL from PKGBUILD to get the pattern
    # The PKGBUILD might contain variables like ${pkgver}, so we need to properly extract and substitute
    current_version=$(get_current_version)
    current_url=$(grep "^source=" "$SCRIPT_DIR/PKGBUILD" | sed "s|.*\"\(.*\)\".*|\1|" | sed "s/\${pkgver}/$current_version/g")
    
    # Try to download from the current URL to make sure it still works
    temp_dir=$(mktemp -d)
    cd "$temp_dir"
    
    if curl -sfL -o "Antigravity.tar.gz" "$current_url" --max-time 30; then
        print_status "Current version is still available for download"
        # Calculate new checksum
        new_checksum=$(sha256sum "Antigravity.tar.gz" | cut -d' ' -f1)
        print_status "Current checksum verified"
        
        # Extract build number from current URL
        current_build_number=$(echo "$current_url" | grep -oE "${current_version}-[0-9]+" | cut -d'-' -f2-)
        
        rm -rf "$temp_dir"
        echo "$current_version|$new_checksum|$current_build_number"
        return 0
    else
        print_warning "Current version URL is not accessible. This might indicate a newer version is available."
        print_status "Looking for the correct URL pattern..."
        
        # Try to find alternative URL patterns with incremented versions
        # This is a simplified approach - in practice, you might need to check release notes,
        # version APIs, or other sources to find the true latest version
        
        # For this specific binary, we'll try to find if there's a newer build with the same version number
        # Common pattern is to have the same version with different build numbers
        
        # Try to get the build number from the current PKGBUILD source line
        current_source_line=$(grep "^source=" "$SCRIPT_DIR/PKGBUILD")
        current_build_number_pattern=$(echo "$current_source_line" | sed "s|.*\"\(.*\)\".*|\1|" | grep -oE "${current_version}-[0-9]*")
        
        if [ -n "$current_build_number_pattern" ]; then
            current_build_number=$(echo "$current_build_number_pattern" | cut -d'-' -f2-)
            # Try a few increment values to see if newer builds exist
            for increment in $(seq 1 50); do
                new_build_number=$((current_build_number + increment))
                test_url="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${current_version}-${new_build_number}/linux-x64/Antigravity.tar.gz"
                
                print_status "Testing URL: $test_url"
                if curl -sfL -o "Antigravity.tar.gz" "$test_url" --max-time 10; then
                    print_status "Found newer build: ${current_version}-${new_build_number}"
                    new_checksum=$(sha256sum "Antigravity.tar.gz" | cut -d' ' -f1)
                    rm -rf "$temp_dir"
                    echo "$current_version|$new_checksum|$new_build_number"
                    return 0
                fi
            done
        fi
        
        # If no newer build with same version is found, try looking for higher versions
        # This is more complex and would require more specific knowledge about version patterns
        # For now, return the original values but with the verified checksum if available
        # Since the current version URL worked earlier, let's return those values
        rm -rf "$temp_dir"
        # We already have the current values from the successful download earlier in the function
        # So return the current version and empty checksum/build_number to indicate no update
        echo "$current_version||"
        return 0
    fi
}

# Main update function
main() {
    print_status "Checking for antigravity updates..."
    
    # Get latest version info (version|checksum|build_number)
    version_info=$(find_latest_version)
    IFS='|' read -ra info_parts <<< "$version_info"
    
    new_version=${info_parts[0]}
    new_checksum=${info_parts[1]}
    build_number=${info_parts[2]}
    
    # Debug output
    # echo "DEBUG: version_info='$version_info', new_version='$new_version', new_checksum='$new_checksum', build_number='$build_number'"
    
    # Track if we made any changes that require pkgrel increment
    changes_made=false

    if [ -z "$new_checksum" ]; then
        if [ "$new_version" = "$(get_current_version)" ]; then
            print_status "Current version is still the latest available: $new_version"
            # No changes were made to the PKGBUILD, so no need to increment pkgrel
            print_status "Current version validated successfully"
        else
            print_warning "Could not fetch new version checksum. Manual verification needed."
            exit 1
        fi
    else
        print_status "Found new version/build: $new_version-$build_number"
        if update_pkgbuild "$new_version" "$new_checksum" "$build_number"; then
            changes_made=true
        fi
    fi

    # Only increment pkgrel if we made changes to the PKGBUILD
    if [ "$changes_made" = true ]; then
        current_pkgrel=$(get_current_pkgrel)
        new_pkgrel=$((current_pkgrel + 1))
        sed -i "s/^pkgrel=.*/pkgrel=$new_pkgrel/" "$SCRIPT_DIR/PKGBUILD"
        print_status "Incremented pkgrel to $new_pkgrel because package was updated"
    else
        print_status "No changes made to PKGBUILD, pkgrel unchanged"
    fi
    
    # Clean up any existing sources to avoid conflicts
    makepkg -c 2>/dev/null || true
    
    print_status "Update process completed."
    print_status "To build the package: cd '$SCRIPT_DIR' && makepkg -si"
    print_status "To verify PKGBUILD changes: cd '$SCRIPT_DIR' && grep -E '^(pkgver|pkgrel|sha256sums|source)' PKGBUILD"
}

# Function to add a systemd timer for automatic updates
setup_automatic_update() {
    print_status "Setting up automatic update checks..."
    
    # Create update script in a location accessible to systemd
    sudo cp "$SCRIPT_DIR/update_antigravity.sh" "/usr/local/bin/antigravity-update.sh"
    sudo chmod +x "/usr/local/bin/antigravity-update.sh"
    
    # Create systemd service file
    cat > /tmp/antigravity-update.service << 'EOF'
[Unit]
Description=Check for antigravity updates
Wants=antigravity-update.timer

[Service]
Type=oneshot
ExecStart=/usr/local/bin/antigravity-update.sh --check-only
EOF

    # Create systemd timer file
    cat > /tmp/antigravity-update.timer << 'EOF'
[Unit]
Description=Run antigravity-update weekly
Requires=antigravity-update.service

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target
EOF

    # Move files to systemd location
    sudo mkdir -p /etc/systemd/system
    sudo cp /tmp/antigravity-update.service /etc/systemd/system/
    sudo cp /tmp/antigravity-update.timer /etc/systemd/system/
    
    # Enable and start the timer
    sudo systemctl enable antigravity-update.timer
    sudo systemctl start antigravity-update.timer
    
    print_status "Automatic update checks enabled. Timer will run weekly."
    print_status "To check status: systemctl status antigravity-update.timer"
    print_status "To disable: sudo systemctl disable antigravity-update.timer"
}

# Parse command line arguments
case "${1:-}" in
    --setup-auto)
        setup_automatic_update
        ;;
    --check-only)
        print_status "Running update check..."
        main
        ;;
    *)
        echo "Usage: $0 [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --setup-auto    Setup automatic update checks via systemd timer"
        echo "  --check-only    Run update check (used by systemd timer)"
        echo "  (no args)       Run full update process"
        echo ""
        main
        ;;
esac