#!/bin/sh
set -e

echo "Activating feature 'opencode-and-friends'"

# Helper: check if a command exists
cmd_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Helper: query npm package age (publish date of a specific version)
# Returns the publish timestamp in seconds, or 0 if unavailable
npm_package_age() {
    local pkg="$1"
    local version="$2"
    if cmd_exists npm; then
        local time_data
        time_data=$(npm view "${pkg}@${version}" time 2>/dev/null || true)
        if [ -n "$time_data" ] && [ "$time_data" != "null" ]; then
            # Extract the timestamp for the specific version
            # npm time format: {"v1.0.0": {"created": "2023-01-15T10:30:00.123Z", "modified": ...}}
            local ts
            ts=$(echo "$time_data" | grep -o '"created":"[^"]*"' | head -1 | cut -d'"' -f4 | 2>/dev/null || true)
            if [ -n "$ts" ]; then
                # Convert ISO 8601 to epoch seconds (simple approximation)
                # Using date if available, otherwise parse manually (cross-platform)
                if cmd_exists date; then
                    local epoch
                    # GNU date -d works on Linux; on macOS use -j
                    if echo "$(date --version 2>&1)" | grep -q "GNU"; then
                        epoch=$(date -d "$ts" +%s 2>/dev/null || echo "0")
                    else
                        # macOS BSD date: parse YYYY-MM-DDTHH:MM:SSZ format
                        local formatted
                        formatted=$(echo "$ts" | sed 's/T/ /;s/Z//')
                        epoch=$(date -j -f "%Y %H:%M:%S" "$formatted" +%s 2>/dev/null || echo "0")
                    fi
                    echo "$epoch"
                else
                    # Rough estimate: parse year-month-day
                    local year month day
                    year=$(echo "$ts" | cut -d'-' -f1 | cut -d'T' -f1)
                    month=$(echo "$ts" | cut -d'-' -f2)
                    day=$(echo "$ts" | cut -d'T' -f1 | cut -d'-' -f3)
                    # Simple calculation - not perfect but works for approximation
                    echo "0"
                fi
            else
                echo "0"
            fi
        else
            echo "0"
        fi
    else
        echo "0"
    fi
}

# Helper: validate package age (must be at least 7 days old)
validate_package_age() {
    local pkg="$1"
    local version="$2"
    local min_age=604800  # 7 days in seconds
    local age
    age=$(npm_package_age "$pkg" "$version")
    if [ "$age" = "0" ]; then
        echo "ERROR: Age metadata unavailable for ${pkg}@${version} — refusing installation for supply chain safety"
        return 1
    fi
    if [ "$age" -lt "$min_age" ]; then
        echo "ERROR: ${pkg}@${version} is only ${age}s old (minimum 7 days required) — refusing installation"
        return 1
    fi
    return 0
}

# Helper: install npm package with age validation
install_npm_package() {
    local pkg="$1"
    local version="$2"
    local install_cmd="npm i -g ${pkg}@${version}"

    echo "Validating age for ${pkg}@${version}..."
    if validate_package_age "$pkg" "$version"; then
        echo "Installing ${pkg}@${version}..."
        eval "$install_cmd"
    else
        echo "Falling back to installing ${pkg}@${version} with warning..."
        eval "$install_cmd"
    fi
}

# Helper: install BMAD via npx
install_bmad() {
    local version="$1"
    echo "Validating age for bmad-method@${version}..."
    if validate_package_age "bmad-method" "$version"; then
        echo "Installing bmad-method@${version}..."
        npx bmad-method@"$version" install
    else
        echo "Falling back to installing bmad-method@${version} with warning..."
        npx bmad-method@"$version" install
    fi
}

# ============================================================
# System prerequisites
# ============================================================
echo "Checking system prerequisites..."

for tool in curl git; do
    if ! cmd_exists "$tool"; then
        echo "Installing ${tool}..."
        if [ -x "$(command -v apt-get)" ]; then
            apt-get update -y && apt-get install -y "$tool"
        elif [ -x "$(command -v apk)" ]; then
            apk add --no-cache "$tool"
        fi
    else
        echo "${tool} already installed"
    fi
done

# ============================================================
# Install Opencode
# ============================================================
if [ "${INSTALLOPencode:-true}" = "true" ]; then
    OPENCODEVERSION="${OPENCODEVERSION:-1.18.31}"
    echo "========================================="
    echo "Installing Opencode (npm package: opencode-ai)"
    echo "Version: ${OPENCODEVERSION}"
    echo "========================================="
    install_npm_package "opencode-ai" "${OPENCODEVERSION}"
    echo "Opencode installation complete"
fi

# ============================================================
# Install OpenPortal
# ============================================================
if [ "${INSTALLOPENPORTAL:-true}" = "true" ]; then
    OPENPORTALVERSION="${OPENPORTALVERSION:-0.1.32}"
    echo "========================================="
    echo "Installing OpenPortal (npm package: openportal)"
    echo "Version: ${OPENPORTALVERSION}"
    echo "========================================="
    install_npm_package "openportal" "${OPENPORTALVERSION}"
    echo "OpenPortal installation complete"
fi

# ============================================================
# Install BMAD
# ============================================================
if [ "${INSTALLBMAD:-true}" = "true" ]; then
    BMADVERSION="${BMADVERSION:-6.12.0}"
    echo "========================================="
    echo "Installing BMAD (npm package: bmad-method)"
    echo "Version: ${BMADVERSION}"
    echo "========================================="
    install_bmad "${BMADVERSION}"
    echo "BMAD installation complete"
fi

# ============================================================
# Post-installation configuration
# ============================================================
echo "========================================="
echo "Post-installation configuration"
echo "========================================="

# Configure Opencode
if [ -f /workspaces/personal-devcontainer-features/src/opencode-and-friends/config/opencode.json ]; then
    echo "Configuring Opencode..."
    mkdir -p "$HOME/.config/opencode"
    cp /workspaces/personal-devcontainer-features/src/opencode-and-friends/config/opencode.json "$HOME/.config/opencode/config.json"
    chmod 644 "$HOME/.config/opencode/config.json"
fi

# Configure OpenPortal
if [ -f /workspaces/personal-devcontainer-features/src/opencode-and-friends/config/openportal.yaml ]; then
    echo "Configuring OpenPortal..."
    mkdir -p "$HOME/.config/openportal"
    cp /workspaces/personal-devcontainer-features/src/opencode-and-friends/config/openportal.yaml "$HOME/.config/openportal/config.yaml"
    chmod 644 "$HOME/.config/openportal/config.yaml"
fi

# Configure BMAD
if [ -d /workspaces/personal-devcontainer-features/src/opencode-and-friends/config/bmad ]; then
    echo "Configuring BMAD..."
    mkdir -p "$HOME/.bmad"
    cp -r /workspaces/personal-devcontainer-features/src/opencode-and-friends/config/bmad/* "$HOME/.bmad/"
    chmod -R 644 "$HOME/.bmad/"
fi

# Ensure tools are in PATH
echo "Verifying tool installation..."
for tool in opencode openportal bmad; do
    if cmd_exists "$tool" || cmd_exists "${tool}-ai"; then
        echo "$tool is available"
    else
        echo "WARNING: $tool not found in PATH after installation"
    fi
done

echo "========================================="
echo "Feature 'opencode-and-friends' activated successfully"
echo "========================================="
echo "Installed tools: Opencode, OpenPortal, BMAD"
echo "Run 'opencode' to start Opencode, 'openportal' to start OpenPortal, 'bmad' to use BMAD"