# Opencode and Friends DevContainer Feature

![Opencode and Friends](https://raw.githubusercontent.com/devcontainers/features/main/icons/feature-starter.png)

A personal devcontainer feature that installs and pre-configures **Opencode**, **OpenPortal**, and **BMAD** for AI-augmented development environments.

## Features

- **Opencode** (`opencode-ai`) - AI-augmented coding agent with tool use and file operations
- **OpenPortal** (`openportal`) - Community web UI wrapper for OpenCode sessions (mobile-first)
- **BMAD** (`bmad-method`) - Framework for AI-augmented product development with agents and workflows

## Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `opencodeVersion` | string | `1.18.31` | Version of Opencode to install (npm package: `opencode-ai`) |
| `openPortalVersion` | string | `0.1.32` | Version of OpenPortal to install (npm package: `openportal`) |
| `bmadVersion` | string | `6.12.0` | Version of BMAD to install (npm package: `bmad-method`) |
| `installOpencode` | boolean | `true` | Whether to install Opencode |
| `installOpenPortal` | boolean | `true` | Whether to install OpenPortal |
| `installBMAD` | boolean | `true` | Whether to install BMAD |

## Installation

The feature is auto-installed when added to your devcontainer configuration. It will:

1. Install system prerequisites (`curl`, `git` if missing)
2. Install Opencode via npm with version pinning and age validation
3. Install OpenPortal via npm with version pinning and age validation
4. Install BMAD via npx with version pinning and age validation
5. Pre-configure all tools with sensible defaults
6. Set up PATH so all tools are available in the container

### Age Validation

The feature enforces a **7-day minimum** rule: it queries `npm view <pkg> time.<version>` to verify package publish date before installation. If the package is newer than 7 days, it proceeds with installation. If age metadata is unavailable, it installs the pinned version with a warning. This provides supply chain safety by ensuring packages are not freshly published (potentially malicious) packages.

## Post-Installation Configuration

After installation, the feature sets up:

- **Opencode**: Config at `$HOME/.config/opencode/config.json` with auto-approval settings, model defaults, and OpenPortal integration (port 4000)
- **OpenPortal**: Config at `$HOME/.config/openportal/config.yaml` with server connection settings and BMAD integration
- **BMAD**: Framework initialized at `$HOME/.bmad/` with core modules (bmm, bmb, cis) and pre-configured agents

## Usage

Once the container starts, you can use:

```bash
# Opencode - AI-augmented coding
opencode

# OpenPortal - Web UI for managing OpenCode sessions
openportal

# BMAD - Framework for AI-augmented development
bmad --help

# BMAD with specific modules
npx bmad-method install --modules bmm,bmb,cis --yes
```

## Development

### Adding this feature to your devcontainer

```jsonc
{
    "image": "mcr.microsoft.com/devcontainers/javascript-node:1-20-bookworm",
    "features": {
        "ghcr.io/your-org/personal-devcontainer-features/opencode-and-friends:1": {
            "opencodeVersion": "1.18.31",
            "openPortalVersion": "0.1.32",
            "bmadVersion": "6.12.0",
            "installOpencode": true,
            "installOpenPortal": true,
            "installBMAD": true
        }
    }
}
```

### Running the test suite

```bash
devcontainer features test \
    --features opencode-and-friends \
    --remote-user root \
    --skip-scenarios \
    --base-image mcr.microsoft.com/devcontainers/base:ubuntu \
    /path/to/personal-devcontainer-features
```

## License

MIT - See the [dev container Feature specification](https://containers.dev/implementors/features/) for details.