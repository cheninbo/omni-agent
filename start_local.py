"""
Omni Agent 本地启动脚本
- 在 8001 端口同时提供 API 和 chat.html
- 同源部署，无 CORS 问题

用法:
  cd omni-agent
  python start_local.py

访问:
  Chat UI: http://localhost:8001/
  API:      http://localhost:8001/health
"""
import os
import sys

# 设置环境变量（在 import 任何 DeerFlow 模块之前）
ROOT = os.path.dirname(os.path.abspath(__file__))
os.environ.setdefault("DEER_FLOW_PROJECT_ROOT", ROOT)
os.environ.setdefault("DEER_FLOW_HOME", os.path.join(ROOT, ".deer-flow"))
os.environ.setdefault("DEER_FLOW_CONFIG_PATH", os.path.join(ROOT, "config.yaml"))
os.environ.setdefault("DEER_FLOW_EXTENSIONS_CONFIG_PATH", os.path.join(ROOT, "extensions_config.json"))
os.environ.setdefault("DEER_FLOW_SKILLS_PATH", os.path.join(ROOT, "skills"))

# 添加后端到 Python 路径
backend_dir = os.path.join(ROOT, "backend")
sys.path.insert(0, backend_dir)

from fastapi.responses import HTMLResponse, RedirectResponse
from app.gateway.app import create_app

app = create_app()

# 读取 chat.html，在根路径直接返回
CHAT_HTML_PATH = os.path.join(ROOT, "chat.html")

@app.get("/", include_in_schema=False)
async def serve_chat():
    """根路径直接返回 chat.html，同源部署无需 CORS"""
    try:
        with open(CHAT_HTML_PATH, "r", encoding="utf-8") as f:
            return HTMLResponse(content=f.read())
    except FileNotFoundError:
        return RedirectResponse(url="/docs")

if __name__ == "__main__":
    import uvicorn
    port = int(os.environ.get("OMNI_PORT", "8001"))
    host = os.environ.get("OMNI_HOST", "0.0.0.0")
    print(f"\n{'='*50}")
    print(f"  Omni Agent")
    print(f"{'='*50}")
    print(f"  Chat:   http://localhost:{port}/")
    print(f"  API:    http://localhost:{port}/health")
    print(f"  Docs:   http://localhost:{port}/docs")
    print(f"{'='*50}\n")
    uvicorn.run(app, host=host, port=port, log_level="info")
