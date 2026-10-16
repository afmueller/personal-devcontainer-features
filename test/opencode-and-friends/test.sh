#!/bin/bash

# This test file will be executed against an auto-generated devcontainer.json that
# includes the 'opencode-and-friends' Feature with no options.
#
# For more information, see: https://github.com/devcontainers/cli/blob/main/docs/features/test.md
#
# Thus, the value of all options will fall back to the default value in 
# the Feature's 'devcontainer-feature.json'.
# For the 'opencode-and-friends' feature, that means:
# - opencodeVersion default: '1.18.31'
# - openPortalVersion default: '0.1.32'
# - bmadVersion default: '6.12.0'
# - installOpencode default: true
# - installOpenPortal default: true
# - installBMAD default: true
#
# These scripts are run as 'root' by default. Although that can be changed
# with the '--remote-user' flag.
#
# This test can be run with the following command:
#
#    devcontainer features test \ 
#                  --features opencode-and-friends   \
#                  --remote-user root \
#                  --skip-scenarios   \
#                  --base-image mcr.microsoft.com/devcontainers/base:ubuntu \
#                  /path/to/this/repo
#
set -e

# Optional: Import test library bundled with the devcontainer CLI
# See https://github.com/devcontainers/cli/blob/HEAD/docs/features/test.md#dev-container-features-test-lib
# Provides the 'check' and 'reportResults' commands.
source dev-container-features-test-lib

# Feature-specific tests
# The 'check' command comes from the dev-container-features-test-lib. Syntax is...
check "execute command" bash -c "opencode --version | grep '1.18.31'"
check "execute command" bash -c "openportal --version | grep '0.1.32'"
check "execute command" bash -c "bmad --version | grep '6.12.0'"

# Report results
# If any of the checks above exited with a non-zero exit code, the test will fail.
reportResults