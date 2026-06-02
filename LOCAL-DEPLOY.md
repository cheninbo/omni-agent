# Omni-Agent 本地部署指南

## 前提

- Python 3.12+
- Node.js 22+ (前端可选)
- sub2api 运行在 localhost:41808

## 方式一：Python venv 直接部署（推荐）

```bash
# 1. Clone
git clone https://github.com/cheninbo/omni-agent.git
cd omni-agent

# 2. 创建数据目录
mkdir -p .deer-flow/data

# 3. 安装后端依赖
cd backend
pip install uv
uv sync --no-dev
cd ..

# 4. 设置环境变量
export DEER_FLOW_PROJECT_ROOT=$(pwd)
export DEER_FLOW_HOME=$(pwd)/.deer-flow
export DEER_FLOW_CONFIG_PATH=$(pwd)/config.yaml
export DEER_FLOW_EXTENSIONS_CONFIG_PATH=$(pwd)/extensions_config.json
export DEER_FLOW_SKILLS_PATH=$(pwd)/skills
export BETTER_AUTH_SECRET=omni-agent-secret-$(openssl rand -hex 16)
export DEER_FLOW_INTERNAL_AUTH_TOKEN=omni-internal-$(openssl rand -hex 16)

# 5. 启动后端
cd backend
PYTHONPATH=. uv run uvicorn app.gateway.app:app --host 0.0.0.0 --port 8001
```

## 方式二：Docker Compose 部署

```bash
# 1. Clone
git clone https://github.com/cheninbo/omni-agent.git
cd omni-agent

# 2. 创建数据目录
mkdir -p .deer-flow/data

# 3. 启动（包含 gateway + web 前端）
docker compose -f docker-compose.omni.yaml up -d --build
```

## Windows PowerShell 部署

```powershell
# 1. Clone
git clone https://github.com/cheninbo/omni-agent.git
cd omni-agent

# 2. 创建数据目录
New-Item -ItemType Directory -Force -Path .deer-flow\data

# 3. 安装后端依赖
cd backend
pip install uv
uv sync --no-dev
cd ..

# 4. 设置环境变量
$env:DEER_FLOW_PROJECT_ROOT = $pwd.Path
$env:DEER_FLOW_HOME = "$pwd\.deer-flow"
$env:DEER_FLOW_CONFIG_PATH = "$pwd\config.yaml"
$env:DEER_FLOW_EXTENSIONS_CONFIG_PATH = "$pwd\extensions_config.json"
$env:DEER_FLOW_SKILLS_PATH = "$pwd\skills"
$env:BETTER_AUTH_SECRET = "omni-agent-secret-$( -join ((1..32) | ForEach-Object { '{0:x2}' -f (Get-Random -Maximum 256) }))"
$env:DEER_FLOW_INTERNAL_AUTH_TOKEN = "omni-internal-$( -join ((1..32) | ForEach-Object { '{0:x2}' -f (Get-Random -Maximum 256) }))"

# 5. 启动后端
cd backend
$env:PYTHONPATH = "."
uv run uvicorn app.gateway.app:app --host 0.0.0.0 --port 8001
```

## 首次使用

1. 访问 http://localhost:8001/docs 查看 API 文档
2. 访问 http://localhost:2026 使用 Web UI (Docker 部署时)
3. 或直接打开 chat.html 使用轻量聊天界面

### 创建管理员账号

首次部署需要通过 API 创建管理员：

```bash
curl -X POST http://localhost:8001/api/v1/auth/setup \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@omni-agent.dev","password":"Omni2026!","name":"Admin"}'
```

或者访问 http://localhost:8001/setup (如果前端可用)

## 端口说明

| 端口 | 服务 | 说明 |
|------|------|------|
| 8001 | Gateway API | 后端 API 服务 |
| 2026 | Web UI | 聊天界面 (Docker) |
| 41808 | sub2api | 模型网关 (外部) |

## 配置说明

- `config.yaml` — 主配置 (模型、沙箱、技能等)
- `extensions_config.json` — MCP 服务器和技能状态
- `.env` — 环境变量 (本地部署用 localhost，Docker 用 host.docker.internal)
