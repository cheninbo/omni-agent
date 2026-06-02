#!/bin/bash
# Omni-Agent Deploy Script
# 全能助手部署脚本 - 接入现有 sub2api 网络

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$SCRIPT_DIR"
export DEER_FLOW_PROJECT_ROOT="$PROJECT_ROOT"
export DEER_FLOW_HOME="$PROJECT_ROOT/.deer-flow"
export DEER_FLOW_CONFIG_PATH="$PROJECT_ROOT/config.yaml"
export DEER_FLOW_SKILLS_PATH="$PROJECT_ROOT/skills"
export DEER_FLOW_REPO_ROOT="$PROJECT_ROOT"
export DEER_FLOW_DOCKER_SOCKET="/var/run/docker.sock"
export BETTER_AUTH_SECRET="${BETTER_AUTH_SECRET:-omni-agent-secret-change-me}"
export DEER_FLOW_INTERNAL_AUTH_TOKEN="${DEER_FLOW_INTERNAL_AUTH_TOKEN:-omni-internal-token-change-me}"
export PORT="${PORT:-2026}"

echo "========================================="
echo "  Omni-Agent 全能助手部署"
echo "  DeerFlow 2.0 + Self-Evolution Engine"
echo "========================================="

# Create runtime directories
mkdir -p "$DEER_FLOW_HOME/data"
mkdir -p "$DEER_FLOW_HOME/threads"

# Ensure config.yaml exists
if [ ! -f "$DEER_FLOW_CONFIG_PATH" ]; then
    echo "ERROR: config.yaml not found at $DEER_FLOW_CONFIG_PATH"
    exit 1
fi

echo "[1/4] Building Docker images..."
cd "$PROJECT_ROOT/docker"

# Build with custom network to reach sub2api
docker compose -f docker-compose.yaml build \
    --build-arg NPM_REGISTRY="${NPM_REGISTRY:-}" \
    gateway frontend nginx

echo "[2/4] Connecting to sub2api network..."
# Ensure the sub2api network exists and connect
SUBNET=$(docker network ls --filter name=sub2api -q)
if [ -z "$SUBNET" ]; then
    echo "  sub2api network not found, creating bridge network..."
    docker network create sub2api-deploy_default 2>/dev/null || true
fi

echo "[3/4] Starting services..."
docker compose -f docker-compose.yaml up -d

echo "[4/4] Verifying deployment..."
sleep 5

# Health check
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:${PORT}/api/health 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    echo ""
    echo "========================================="
    echo "  Omni-Agent is running!"
    echo "  Web UI: http://localhost:${PORT}"
    echo "  API:    http://localhost:${PORT}/api"
    echo "========================================="
    echo ""
    echo "Active Skills:"
    ls -1 "$DEER_FLOW_SKILLS_PATH/custom/" 2>/dev/null | while read skill; do
        echo "  - $skill"
    done
    echo ""
    echo "Self-evolution: ENABLED"
    echo "Model backend: sub2api (http://host.docker.internal:41808)"
else
    echo "WARNING: Health check returned $HTTP_CODE"
    echo "Check logs: docker compose -f docker/docker-compose.yaml logs gateway"
fi
