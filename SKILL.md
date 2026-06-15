---
name: weixin-channels-download
description: >-
  Download WeChat Channels (微信视频号) videos from share links such as
  weixin.qq.com/sph/* or channels.weixin.qq.com. Parses share URLs via API,
  fetches H.264/H.265 direct links, and saves MP4 files. Use when the user
  asks to download, save, or fetch a 视频号/微信视频号/Channels video, or
  shares a weixin.qq.com/sph URL.
license: MIT
homepage: https://github.com/kakacn/weixin-channels-download
metadata:
  {"openclaw":{"requires":{"bins":["curl","jq","file"]},"emoji":"📹","homepage":"https://github.com/kakacn/weixin-channels-download"}}
---

# 微信视频号视频下载

## Quick Start

1. 确认用户给出分享链接（`https://weixin.qq.com/sph/...`）
2. **优先执行** `{baseDir}/scripts/download.sh`
3. 校验输出为 MP4 且体积合理
4. 向用户汇报路径、大小、作者与描述摘要

```bash
bash {baseDir}/scripts/download.sh "SHARE_URL" [OUTPUT_DIR]
```

`{baseDir}` 为 skill 安装目录（OpenClaw 会自动替换）。默认输出到 `downloads/`。

## 前置依赖

- `curl`、`jq`、`file`（macOS 通常已自带；Linux 缺 `jq` 时 `brew install jq` 或 `apt install jq`）
- 网络可访问 `sph.litao.workers.dev` 与 `finder.video.qq.com`
- 若 agent 在沙箱容器内运行，容器中也需有 `curl` 和 `jq`

## 任务清单

```
- [ ] 1. 拿到分享链接
- [ ] 2. 运行 {baseDir}/scripts/download.sh
- [ ] 3. 确认 file 输出含 "MP4" 且体积 > 100KB
- [ ] 4. 向用户汇报结果
```

脚本失败时再走下方手动步骤。

## 背景（必读）

分享页是 SPA，会跳转到 `channels.weixin.qq.com`；`yt-dlp` 与直接 `curl` 页面均**无法**拿到视频地址，必须先解析 API。

## 手动工作流

```
分享链接 → 解析 API → 提取 videoUrl → curl 下载 → 校验 MP4
```

### 1. 解析

```bash
curl -s -X POST "https://sph.litao.workers.dev/api/fetch_video_profile" \
  -H "Content-Type: application/json" \
  -d '{"url":"SHARE_URL"}'
```

视频地址优先级：

1. `data.feedInfo.h264VideoInfo.videoUrl` — 默认
2. `data.feedInfo.videoUrl`
3. `data.feedInfo.h265VideoInfo.videoUrl` — 体积更小

元数据：`data.authorInfo.nickname`、`data.feedInfo.description`、`data.feedInfo.coverUrl`

### 2. 下载

直链在 `finder.video.qq.com`，参数含 `token`/`sign`，**有时效**。

```bash
curl -L \
  -A "Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15" \
  -H "Referer: https://weixin.qq.com/" \
  -o "OUTPUT.mp4" \
  "VIDEO_URL"
```

必须带 `Referer: https://weixin.qq.com/`，否则 CDN 常 403。

### 3. 校验

```bash
ls -lh OUTPUT.mp4
file OUTPUT.mp4
```

异常信号：体积 < 100KB、非 MP4、HTTP 403/404。

## 文件命名

脚本默认：`{作者}_{描述前30字}.mp4`，去除 `\ / : * ? " < > |`。描述为空时用 `createtime` 时间戳。用户指定路径时遵从用户。

## 不可行方案

| 方法 | 原因 |
|------|------|
| `yt-dlp` | 不支持 channels.weixin.qq.com |
| 直接 `curl` 分享页 | 仅空壳 HTML |
| 无 Referer 下载直链 | CDN 403 |

## 失败回退

1. 解析失败 → 重试一次 → 仍失败则给在线页 https://sph.litao.workers.dev/
2. 下载 403/过期 → 重新解析后立即下载
3. 需在微信 PC 内拦截 → [wx_channels_download](https://github.com/ltaoo/wx_channels_download)

## 完成汇报

- 保存路径与文件大小
- 作者、描述摘要
- 画质（H.264 / H.265）

## 更多示例

见 [examples.md](examples.md)
