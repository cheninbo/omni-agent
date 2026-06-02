#!/bin/bash
# verify-deploy.sh - 部署验证脚本
set -e

echo "========================================="
echo "  Omni-Agent 部署验证"
echo "========================================="
echo ""

PASS=0
WARN=0
FAIL=0

check() {
    local label="$1" ok="$2"
    if [ "$ok" = "yes" ]; then
        echo "  [OK] $label"
        PASS=$((PASS+1))
    else
        echo "  [FAIL] $label"
        FAIL=$((FAIL+1))
    fi
}

warn() {
    local label="$1" ok="$2"
    if [ "$ok" = "yes" ]; then
        echo "  [OK] $label"
        PASS=$((PASS+1))
    else
        echo "  [WARN] $label"
        WARN=$((WARN+1))
    fi
}

# 1. 系统环境
echo "[1/7] 系统环境"
check "Python 3.12+" "$(python3 --version 2>/dev/null | grep -q '3.1[2-9]' && echo yes || echo no)"
warn "Docker" "$(docker --version &>/dev/null && echo yes || echo no)"
warn "Docker Compose" "$(docker compose version &>/dev/null && echo yes || echo no)"
echo ""

# 2. 配置文件
echo "[2/7] 配置文件"
check "config.yaml" "$([ -f config.yaml ] && echo yes || echo no)"
check "extensions_config.json" "$([ -f extensions_config.json ] && echo yes || echo no)"
warn ".env" "$([ -f .env ] && echo yes || echo no)"
echo ""

# 3. 技能
echo "[3/7] 自定义技能"
SKILL_COUNT=$(find skills/custom -name "SKILL.md" 2>/dev/null | wc -l)
echo "  自定义技能: $SKILL_COUNT 个"
for f in $(find skills/custom -name "SKILL.md" 2>/dev/null); do
    name=$(basename $(dirname "$f"))
    echo "    - $name"
done
check "至少 1 个自定义技能" "$([ $SKILL_COUNT -ge 1 ] && echo yes || echo no)"
echo ""

# 4. 后端依赖
echo "[4/7] 后端依赖"
check "backend/.venv" "$([ -d backend/.venv ] && echo yes || echo no)"
check "backend/uv.lock" "$([ -f backend/uv.lock ] && echo yes || echo no)"
check "backend/packages/harness" "$([ -d backend/packages/harness ] && echo yes || echo no)"
echo ""

# 5. sub2api 连通性
echo "[5/7] 模型网关 (sub2api)"
SUB2API=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:41808/ 2>/dev/null || echo "000")
if [ "$SUB2API" != "000" ]; then
    echo "  [OK] sub2api 可访问 (HTTP $SUB2API)"
    PASS=$((PASS+1))
else
    echo "  [WARN] sub2api 不可达 — 模型调用会失败"
    WARN=$((WARN+1))
fi
echo ""

# 6. Gateway 连通性
echo "[6/7] Gateway 服务"
GW=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8001/health 2>/dev/null || echo "000")
if [ "$GW" = "200" ]; then
    echo "  [OK] Gateway 正在运行"
    PASS=$((PASS+1))
else
    echo "  [INFO] Gateway 未运行 (需先启动)"
fi
echo ""

# 7. 数据目录
echo "[7/7] 数据目录"
check ".deer-flow/data" "$([ -d .deer-flow/data ] && echo yes || echo no)"
echo ""

# 总结
echo "========================================="
echo "  验证结果: 通过=$PASS 警告=$WARN 失败=$FAIL"
echo "========================================="

if [ $FAIL -gt 0 ]; then
    echo "  有 $FAIL 个失败项，需要修复后才能部署"
    exit 1
elif [ $WARN -gt 0 ]; then
    echo "  有 $WARN 个警告，可以部署但建议解决"
else
    echo "  全部通过，可以部署！"
fi
