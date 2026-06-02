#!/bin/bash
# quick-deploy.sh - 在服务器上一键部署
# 用法: bash <(curl -s https://raw.githubusercontent.com/cheninbo/omni-agent/main/quick-deploy.sh)

set -e

echo "========================================"
echo "  Omni-Agent 一键部署"
echo "========================================"

# 1. Clone
if [ ! -d omni-agent ]; then
    git clone https://github.com/cheninbo/omni-agent.git
fi
cd omni-agent

# 2. Setup
mkdir -p .deer-flow/data .deer-flow/threads

if [ ! -f frontend/.env ]; then
    echo "NEXT_PUBLIC_API_URL=http://localhost:2026/api" > frontend/.env
    echo "NEXT_PUBLIC_WS_URL=ws://localhost:2026/ws" >> frontend/.env
fi

# 3. Build & start
export DEER_FLOW_PROJECT_ROOT=$(pwd)
export DEER_FLOW_HOME=$(pwd)/.deer-flow
export DEER_FLOW_CONFIG_PATH=$(pwd)/config.yaml
export DEER_FLOW_EXTENSIONS_CONFIG_PATH=$(pwd)/extensions_config.json
export DEER_FLOW_SKILLS_PATH=$(pwd)/skills
export DEER_FLOW_REPO_ROOT=$(pwd)
export DEER_FLOW_DOCKER_SOCKET=/var/run/docker.sock
export HOME=$HOME
export BETTER_AUTH_SECRET=omni-agent-secret-$(openssl rand -hex 16)
export DEER_FLOW_INTERNAL_AUTH_TOKEN=omni-internal-$(openssl rand -hex 16)
export PORT=2026
export GATEWAY_WORKERS=2

docker compose -f docker/docker-compose.yaml build
docker compose -f docker/docker-compose.yaml up -d

sleep 5
echo ""
echo "========================================"
echo "  Omni-Agent 启动成功!"
echo "  Web UI: http://localhost:2026"
echo "========================================"
