# Omni-Agent Local Deploy (Windows)

## 前提

- Docker Desktop 已安装
- Python 3.12+ 已安装
- Git Bash 可用

## 快速部署

```powershell
# 1. Clone
git clone https://github.com/cheninbo/omni-agent.git
cd omni-agent

# 2. 安装后端依赖
python -m venv .venv
.venv\Scripts\pip install uv
$env:UV_CACHE_DIR = "$pwd\.uv-cache"
cd backend
..\.venv\Scripts\uv.exe sync --no-dev
cd ..

# 3. 创建数据目录
mkdir .deer-flow\data .deer-flow\threads -Force

# 4. 启动
$env:DEER_FLOW_PROJECT_ROOT = $pwd
$env:DEER_FLOW_HOME = "$pwd\.deer-flow"
$env:DEER_FLOW_CONFIG_PATH = "$pwd\config.yaml"
$env:DEER_FLOW_EXTENSIONS_CONFIG_PATH = "$pwd\extensions_config.json"
$env:DEER_FLOW_SKILLS_PATH = "$pwd\skills"
cd backend
PYTHONPATH=. ..\..\.venv\Scripts\uv.exe run --no-sync uvicorn app.gateway.app:app --host 0.0.0.0 --port 8001
```

## 访问

- API: http://localhost:8001
- Web UI (需要前端): http://localhost:2026
