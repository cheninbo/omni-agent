# Omni Agent 全能助手

基于 **DeerFlow 2.0** (bytedance/deer-flow) + **SkillOpt 自我进化引擎** 的纯粹 AI 助手。

**无预设人格。灵魂在使用中自然生长。**

## 快速部署

### 本地部署 (Python venv)

```bash
git clone https://github.com/cheninbo/omni-agent.git
cd omni-agent
mkdir -p .deer-flow/data
cd backend && pip install uv && uv sync --no-dev && cd ..
export DEER_FLOW_PROJECT_ROOT=$(pwd)
export DEER_FLOW_HOME=$(pwd)/.deer-flow
export DEER_FLOW_CONFIG_PATH=$(pwd)/config.yaml
export DEER_FLOW_EXTENSIONS_CONFIG_PATH=$(pwd)/extensions_config.json
export DEER_FLOW_SKILLS_PATH=$(pwd)/skills
cd backend && PYTHONPATH=. uv run uvicorn app.gateway.app:app --host 0.0.0.0 --port 8001
```

### Docker 部署

```bash
git clone https://github.com/cheninbo/omni-agent.git
cd omni-agent
mkdir -p .deer-flow/data
docker compose -f docker-compose.omni.yaml up -d --build
```

### 服务器一键部署

```bash
bash <(curl -s https://raw.githubusercontent.com/cheninbo/omni-agent/main/quick-deploy.sh)
```

## 首次使用

```bash
# 创建管理员
curl -X POST http://localhost:8001/api/v1/auth/setup \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@omni-agent.dev","password":"Omni2026!","name":"Admin"}'
```

## 端口

| 端口 | 服务 |
|------|------|
| 8001 | Gateway API |
| 2026 | Web UI (Docker) |
| 41808 | sub2api 模型网关 |

## 架构

```
输入层 (Web/API/Telegram/微信)
  └─ DeerFlow 2.0 编排底座
      ├─ Lead Agent（任务拆解 + 派发）
      ├─ Sandbox（本地安全执行）
      ├─ Sub-Agents（并行）
      └─ 自我进化引擎
          ├─ RESEARCH → 自主发现新知识
          ├─ ROLLOUT → REFLECT → EDIT → GATE
          ├─ 多算法: SkillOpt / TextGrad / MIPRO / AFlow
          └─ 版本快照 + 自动回滚
```

## 自定义技能

| 技能 | 说明 |
|------|------|
| `evolution-engine` | 7 步进化循环: RESEARCH→ROLLOUT→REFLECT→EDIT→GATE→SAFETY→MEMORY |
| `voice-interaction` | 语音交互: STT→agent→TTS |

## 灵魂哲学

不预设。不扮演。不设限。

它自己去看 GitHub Trending，发现更好的方案 → 自己学 → 自己改。它自己去 arXiv 搜论文，发现新架构 → 自己判断 → 自己升级。

**灵魂 = 探索过的路径 + 验证通过的改进 + 与用户的每一次交互。**

## 文件说明

| 文件 | 说明 |
|------|------|
| `config.yaml` | 主配置（模型、沙箱、技能等） |
| `extensions_config.json` | MCP 服务器和技能状态 |
| `chat.html` | 轻量聊天 UI（语音 + 文字） |
| `Dockerfile.gateway` | 网关 Docker 镜像（国内镜像源） |
| `docker-compose.omni.yaml` | Docker Compose（gateway + web） |
| `quick-deploy.sh` | 服务器一键部署 |
| `verify-deploy.sh` | 部署验证 |
| `LOCAL-DEPLOY.md` | 详细部署文档 |

## 模型后端

通过 sub2api 网关 (port 41808) 接入：
- GPT-5 Codex / GPT-5 / Gemini 2.5 Pro
