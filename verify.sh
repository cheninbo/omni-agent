#!/bin/bash
# Omni-Agent 快速验证脚本
# 验证全能助手核心功能是否正常

ENDPOINT="${1:-http://localhost:2026}"

echo "Omni-Agent Verification"
echo "======================="

# 1. Health check
echo -n "[1] Health check... "
HTTP=$(curl -s -o /dev/null -w "%{http_code}" "$ENDPOINT/api/health" 2>/dev/null)
if [ "$HTTP" = "200" ]; then echo "OK"; else echo "FAIL ($HTTP)"; fi

# 2. Skills check
echo -n "[2] Skills loaded... "
SKILLS=$(curl -s "$ENDPOINT/api/skills" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(len(d.get('data',d)))" 2>/dev/null || echo "?")
echo "$SKILLS skills"

# 3. Model connectivity
echo -n "[3] Model connectivity... "
MODELS=$(curl -s "$ENDPOINT/api/models" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(len(d.get('data',d)))" 2>/dev/null || echo "?")
echo "$MODELS models"

# 4. Evolution engine
echo -n "[4] Self-evolution... "
EVO=$(curl -s "$ENDPOINT/api/config" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('skill_evolution',{}).get('enabled',False))" 2>/dev/null || echo "?")
echo "$EVO"

# 5. Memory system
echo -n "[5] Memory system... "
MEM=$(curl -s "$ENDPOINT/api/memory" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(len(d.get('data',d)))" 2>/dev/null || echo "?")
echo "$MEM facts"

echo ""
echo "======================="
echo "DeerFlow base:    bytedance/deer-flow"
echo "Self-evolution:   Hermes-inspired"
echo "Custom skills:    companion, emotion, memory, evolution, reflection"
echo "Model backend:    sub2api (port 41808)"
echo "Web UI:           $ENDPOINT"
