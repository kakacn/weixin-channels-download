# weixin-channels-download

Agent Skill：从微信视频号分享链接下载 MP4 视频。

遵循 [Agent Skills 规范](https://agentskills.io/specification)，可用于 **Cursor**、**Claude Code**、**Codex**、**OpenCode**、**GitHub Copilot** 等支持 skills 的 AI 工具。

## 一键安装（推荐给其他人）

把下面链接发给对方即可安装：

### 方式 A：`npx skills`（最省事，支持 60+ Agent）

```bash
# 全局安装到 Cursor / Claude Code 等
npx skills add kakacn/weixin-channels-download -g -y

# 只装到 Cursor
npx skills add kakacn/weixin-channels-download -g -a cursor -y

# 只装到 Claude Code
npx skills add kakacn/weixin-channels-download -g -a claude-code -y
```

也支持完整 URL：

```bash
npx skills add https://github.com/kakacn/weixin-channels-download -g -y
```

### 方式 B：`gh skill`（GitHub CLI）

```bash
gh skill install kakacn/weixin-channels-download weixin-channels-download --agent cursor --scope user
gh skill install kakacn/weixin-channels-download weixin-channels-download --agent claude-code --scope user
```

### 方式 C：curl 一键脚本

```bash
curl -fsSL https://raw.githubusercontent.com/kakacn/weixin-channels-download/main/install.sh | bash -s -- --global --agent all -y
```

仅 Cursor：

```bash
curl -fsSL https://raw.githubusercontent.com/kakacn/weixin-channels-download/main/install.sh | bash -s -- --global --agent cursor -y
```

### 方式 D：手动 clone

```bash
git clone https://github.com/kakacn/weixin-channels-download.git ~/.cursor/skills/weixin-channels-download
chmod +x ~/.cursor/skills/weixin-channels-download/scripts/download.sh
```

Claude Code 路径改为 `~/.claude/skills/weixin-channels-download`。

## 发布到 GitHub（仓库维护者）

本目录即为**独立仓库**内容，可直接推送：

```bash
cd weixin-channels-download
git init
git add .
git commit -m "feat: publish weixin-channels-download agent skill"
gh repo create weixin-channels-download --public --source=. --push
```

推送后，README 中的安装链接即可直接使用。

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

- 需要网络访问微信 CDN 与解析 API
- 视频直链有时效，解析后需尽快下载
- `yt-dlp` 不支持此类链接

## License

MIT
