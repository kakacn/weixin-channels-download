# weixin-channels-download

Agent Skill：从微信视频号分享链接下载 MP4 视频。

遵循 [Agent Skills 规范](https://agentskills.io/specification)，可用于 **OpenClaw**、**Cursor**、**Claude Code**、**Codex**、**OpenCode**、**GitHub Copilot** 等支持 skills 的 AI 工具。

仓库地址：https://github.com/kakacn/weixin-channels-download

## 安装

### OpenClaw（推荐）

```bash
# 当前工作区
openclaw skills install git:kakacn/weixin-channels-download@main

# 全局（所有 agent 可用）
openclaw skills install git:kakacn/weixin-channels-download@main --global
```

验证：

```bash
openclaw skills list
```

手动安装：

```bash
git clone https://github.com/kakacn/weixin-channels-download.git ~/.openclaw/skills/weixin-channels-download
chmod +x ~/.openclaw/skills/weixin-channels-download/scripts/download.sh
```

安装后**新开一个会话**，对 OpenClaw 说：

```
帮我下载这个视频号视频 https://weixin.qq.com/sph/XXXX
```

> OpenClaw 依赖：`curl`、`jq`、`file` 需在 PATH 中。沙箱模式下容器内也需安装这些工具。

### Cursor / Claude Code / Codex（`npx skills`）

```bash
# 全局安装
npx skills add kakacn/weixin-channels-download -g -y

# 只装到 Cursor
npx skills add kakacn/weixin-channels-download -g -a cursor -y

# 只装到 Claude Code
npx skills add kakacn/weixin-channels-download -g -a claude-code -y
```

完整 URL：

```bash
npx skills add https://github.com/kakacn/weixin-channels-download -g -y
```

### GitHub CLI

```bash
gh skill install kakacn/weixin-channels-download weixin-channels-download --agent cursor --scope user
gh skill install kakacn/weixin-channels-download weixin-channels-download --agent claude-code --scope user
```

### curl 一键脚本

全部 agent（含 OpenClaw）：

```bash
curl -fsSL https://raw.githubusercontent.com/kakacn/weixin-channels-download/main/install.sh | bash -s -- --global --agent all -y
```

仅 OpenClaw：

```bash
curl -fsSL https://raw.githubusercontent.com/kakacn/weixin-channels-download/main/install.sh | bash -s -- --global --agent openclaw -y
```

仅 Cursor：

```bash
curl -fsSL https://raw.githubusercontent.com/kakacn/weixin-channels-download/main/install.sh | bash -s -- --global --agent cursor -y
```

### 手动 clone（通用）

| 工具 | 安装路径 |
|------|----------|
| OpenClaw | `~/.openclaw/skills/weixin-channels-download` |
| Cursor | `~/.cursor/skills/weixin-channels-download` |
| Claude Code | `~/.claude/skills/weixin-channels-download` |
| Codex | `~/.codex/skills/weixin-channels-download` |

```bash
git clone https://github.com/kakacn/weixin-channels-download.git ~/.openclaw/skills/weixin-channels-download
chmod +x ~/.openclaw/skills/weixin-channels-download/scripts/download.sh
```

## 使用

安装 skill 后，对 AI 说：

```
帮我下载这个视频号视频 https://weixin.qq.com/sph/XXXX
```

也可直接运行脚本（需 `curl`、`jq`、`file`）：

```bash
bash scripts/download.sh "https://weixin.qq.com/sph/XXXX" ./downloads
```

## 目录结构

```
weixin-channels-download/
├── SKILL.md           # Agent 指令（必需）
├── examples.md        # 使用示例
├── README.md          # 本文件
├── install.sh         # 一键安装脚本
└── scripts/
    └── download.sh    # 下载脚本
```

## 原理简述

1. 调用 `sph.litao.workers.dev` API 解析分享链接
2. 获取 `finder.video.qq.com` 临时直链
3. 带 `Referer: https://weixin.qq.com/` 下载 MP4

## 依赖与限制

- 需要 `curl`、`jq`、`file`
- 需要网络访问微信 CDN 与解析 API
- 视频直链有时效，解析后需尽快下载
- `yt-dlp` 不支持此类链接

## License

MIT
