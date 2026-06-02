#!/bin/bash
# quick-deploy.sh - 服务器一键部署 Omni-Agent
# 用法: bash quick-deploy.sh
# 或者: bash <(curl -s https://raw.githubusercontent.com/cheninbo/omni-agent/main/quick-deploy.sh)

set -e

echo "========================================"
echo "  Omni-Agent 一键部署"
echo "========================================"
echo ""

# 1. Clone
if [ ! -d omni-agent ]; then
    echo "[1/5] 克隆项目..."
    git clone https://github.com/cheninbo/omni-agent.git
fi
cd omni-agent

# 2. 数据目录
echo "[2/5] 创建数据目录..."
mkdir -p .deer-flow/data

# 3. 设置环境变量
echo "[3/5] 配置环境..."
export DEER_FLOW_PROJECT_ROOT=$(pwd)
export DEER_FLOW_HOME=$(pwd)/.deer-flow
export DEER_FLOW_CONFIG_PATH=$(pwd)/config.yaml
export DEER_FLOW_EXTENSIONS_CONFIG_PATH=$(pwd)/extensions_config.json
export DEER_FLOW_SKILLS_PATH=$(pwd)/skills
export DEER_FLOW_REPO_ROOT=$(pwd)
export BETTER_AUTH_SECRET=omni-agent-secret-$(openssl rand -hex 16)
export DEER_FLOW_INTERNAL_AUTH_TOKEN=omni-internal-$(openssl rand -hex 16)
export PORT=2026
export GATEWAY_WORKERS=2

# 4. 安装后端依赖
echo "[4/5] 安装后端依赖..."
cd backend
if ! command -v uv &> /dev/null; then
    pip install uv
fi
uv sync --no-dev
cd ..

# 5. 启动
echo "[5/5] 启动服务..."
cd backend
PYTHONPATH=. uv run uvicorn app.gateway.app:app --host 0.0.0.0 --port 8001 &
BACKEND_PID=$!
cd ..

sleep 3

# 创建管理员
echo ""
echo "创建管理员账号..."
curl -s -X POST http://localhost:8001/api/v1/auth/setup \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@omni-agent.dev","password":"Omni2026!","name":"Admin"}' 2>/dev/null || true

echo ""
echo "========================================"
echo "  Omni-Agent 部署完成!"
echo ""
echo "  API:  http://localhost:8001"
echo "  Docs: http://localhost:8001/docs"
echo "  Chat: 在浏览器打开 chat.html"
echo ""
echo "  管理员: admin@omni-agent.dev / Omni2026!"
echo "  后端 PID: $BACKEND_PID"
echo "========================================"
