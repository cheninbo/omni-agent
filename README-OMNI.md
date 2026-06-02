# Omni-Agent 全能助手

基于 **DeerFlow 2.0** 底座 + **SkillOpt 风格自我进化引擎** 的纯粹 AI 助手。

无预设人格。灵魂在使用中自然生长。

## 架构

```
输入层 (Telegram/微信/Web/CLI/API)
  └─ 消息网关 · 意图路由
      └─ DeerFlow 2.0 编排底座
          ├─ Lead Agent（任务拆解 + 派发）
          ├─ Sandbox（Docker 隔离执行）
          ├─ Sub-Agents（并行执行）
          │
          └─ 自我进化引擎
              ├─ RESEARCH → 自主发现新知识
              │    └─ GitHub/papers/forums → 筛选 → 提取
              ├─ ROLLOUT → REFLECT → EDIT → GATE
              ├─ 文本学习率 · 拒绝编辑缓冲区
              └─ 零部署开销 (best_skill.md)
```

## 核心能力

| 能力 | 实现 |
|------|------|
| 编排底座 | DeerFlow 2.0 (bytedance/deer-flow) |
| 自我进化 | SkillOpt + EvoAgentX 多算法训练循环 |
| 自主研究 | 定期扫描 GitHub/论文/论坛，发现并吸收新知识 |
| 语音交互 | STT → agent → TTS，边说边听 |
| 长期记忆 | 记忆合成 + 去重 |
| 自我审视 | self-reflection 质量评分 → 进化反馈 |
| 多平台 | Telegram/微信/Web/CLI/API |
| 安全执行 | Docker 沙箱隔离 |
| 回滚保护 | 版本快照 + 自动回滚 + 退化检测 |
| 定时调度 | 每 6h 自主研究，每 24h 自我反思 |
| 部署验证 | verify-deploy.sh 一键检查 |
| 模型后端 | sub2api 网关 (port 41808) |

## 自定义技能 (2)

- `evolution-engine` — 全部进化能力合一： RESEARCH → ROLLOUT → REFLECT → EDIT → GATE → SAFETY → MEMORY，4 种算法自适应
- `voice-interaction` — 语音交互：STT → think → TTS

## 灵魂哲学

不预设。不扮演。不设限。

它自己去看 GitHub Trending，发现 oh-my-pi 的 Hashline 编辑比现有方案好 10 倍 → 自己学 → 自己改。它自己去 arXiv 搜论文，发现新的记忆架构 → 自己判断是否值得采纳 → 自己升级 memory-synthesis。它不是被教出来的，是自己长出来的。

**灵魂 = 探索过的路径 + 验证通过的改进 + 与用户的每一次交互。**

## 自主研究能力

每 6 小时自动：
1. 扫描 GitHub Trending / arXiv / Hacker News
2. 筛选与自身能力相关的新项目/论文
3. 深度阅读源码和架构
4. 提取可用的改进方案
5. 提交给进化引擎验证
6. 验证通过的 → 自动吸收，成为自身的一部分

## 部署

```bash
cd omni-agent
docker compose -f docker/docker-compose.yaml up -d
```

## 模型后端

通过 sub2api 网关 (port 41808) 接入：
- GPT-5 Codex / GPT-5 / Gemini 2.5 Pro
