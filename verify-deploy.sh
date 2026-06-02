#!/bin/bash
# Omni-Agent 部署验证脚本
# 检查系统能否成功部署并运行

set -e

echo "========================================="
echo "  Omni-Agent 部署验证"
echo "========================================="
echo ""

# 1. System checks
echo "[1/7] 系统环境检查..."
HAS_DOCKER=$(docker --version 2>/dev/null && echo "yes" || echo "no")
HAS_COMPOSE=$(docker compose version 2>/dev/null && echo "yes" || echo "no")
HAS_PYTHON=$(python3 --version 2>/dev/null && echo "yes" || echo "no")
HAS_MAKE=$(make --version 2>/dev/null | head -1 && echo "yes" || echo "no")

echo "  Docker:        $HAS_DOCKER"
echo "  Docker Compose: $HAS_COMPOSE"
echo "  Python:         $HAS_PYTHON"
echo "  Make:           $HAS_MAKE"

if [ "$HAS_DOCKER" = "no" ]; then
    echo "  [FAIL] Docker 未安装"
    exit 1
fi

# 2. Config check
echo ""
echo "[2/7] 配置文件检查..."
FILES_OK=0
for f in config.yaml extensions_config.json .env; do
    if [ -f "$f" ]; then
        echo "  [OK] $f"
        FILES_OK=$((FILES_OK+1))
    else
        echo "  [MISS] $f"
    fi
done

# 3. Skill check
echo ""
echo "[3/7] 技能文件检查..."
SKILL_COUNT=$(find skills/custom -name "SKILL.md" 2>/dev/null | wc -l)
echo "  自定义技能: $SKILL_COUNT 个"
find skills/custom -name "SKILL.md" 2>/dev/null | while read f; do
    name=$(basename $(dirname "$f"))
    size=$(wc -c < "$f")
    echo "    - $name ($size bytes)"
done

# 4. Docker network check
echo ""
echo "[4/7] Docker 网络检查..."
SUBNET=$(docker network ls --filter name=sub2api -q 2>/dev/null | head -1)
SUBNET_ALL=$(docker network ls 2>/dev/null | grep -c "" || echo "0")
echo "  sub2api 网络: ${SUBNET:-不存在}"
echo "  总网络数: $SUBNET_ALL"

# 5. sub2api connectivity
echo ""
echo "[5/7] sub2api 连通性检查..."
SUB2API=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:41808/ 2>/dev/null || echo "000")
if [ "$SUB2API" != "000" ]; then
    echo "  [OK] sub2api 可访问 (HTTP $SUB2API)"
else
    echo "  [WARN] sub2api 不可达 — 部署后模型调用会失败"
fi

# 6. Build dry-run (check Dockerfiles)
echo ""
echo "[6/7] Dockerfile 完整性检查..."
for df in docker/Dockerfile.* backend/Dockerfile frontend/Dockerfile; do
    if [ -f "$df" ]; then
        echo "  [OK] $df"
    fi
done
if [ -f "docker/docker-compose.yaml" ]; then
    echo "  [OK] docker/docker-compose.yaml"
fi

# 7. Resource check
echo ""
echo "[7/7] 资源检查..."
if [ "$OS" = "Windows_NT" ] || [ -d "/mnt/c" ]; then
    # Windows/WSL
    echo "  平台: Windows"
else
    echo "  平台: Linux/Mac"
fi
FREE_DISK=$(df -h . 2>/dev/null | tail -1 | awk '{print $4}' || echo "?")
echo "  可用磁盘: $FREE_DISK"

# Summary
echo ""
echo "========================================="
echo "  验证结果"
echo "========================================="
PASS=0
WARN=0
[ "$HAS_DOCKER" = "yes" ] && PASS=$((PASS+1)) || WARN=$((WARN+1))
[ "$HAS_COMPOSE" = "yes" ] && PASS=$((PASS+1)) || WARN=$((WARN+1))
[ $FILES_OK -ge 3 ] && PASS=$((PASS+1)) || WARN=$((WARN+1))
[ $SKILL_COUNT -ge 4 ] && PASS=$((PASS+1)) || WARN=$((WARN+1))
[ "$SUB2API" != "000" ] && PASS=$((PASS+1)) || WARN=$((WARN+1))

echo "  通过: $PASS  警告: $WARN"
echo ""
if [ $WARN -eq 0 ]; then
    echo "  可以部署。执行:"
    echo "    cd omni-agent"
    echo "    docker compose -f docker/docker-compose.yaml build"
    echo "    docker compose -f docker/docker-compose.yaml up -d"
else
    echo "  有 $WARN 个警告，建议先解决再部署"
fi
