# BMAD Framework Initialization
# This file is auto-created by the opencode-and-friends devcontainer feature

# Framework version
FRAMEWORK_VERSION="6.12.0"

# Active modules
ACTIVE_MODULES="bmm,bmb,cis"

# Default BMAD command
DEFAULT_BMAD_CMD="npx bmad-method"

# OpenCode integration
OPencode_INTEGRATION="port-4000"

# Agent workspace
AGENT_WORKSPACE="$HOME/.bmad/agents"

# Output directories
PLANNING_ARTIFACTS="{project-root}/_bmad-output/planning-artifacts"
IMPLEMENTATION_ARTIFACTS="{project-root}/_bmad-output/implementation-artifacts"

# Initialize agents
echo "BMAD framework v$FRAMEWORK_VERSION initialized"
echo "Active modules: $ACTIVE_MODULES"
echo "OpenCode integration: $OPencode_INTEGRATION"