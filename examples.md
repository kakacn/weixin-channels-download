# 微信视频号下载示例

## 示例 1：标准分享链接

**输入**

```
https://weixin.qq.com/sph/AroiLZVUTS
```

**命令**（OpenClaw 中 `{baseDir}` 会自动替换为 skill 目录）

```bash
bash {baseDir}/scripts/download.sh "https://weixin.qq.com/sph/AroiLZVUTS" downloads
```

**期望输出**

```
Parsing: https://weixin.qq.com/sph/AroiLZVUTS
Downloading to: downloads/白犀牛通信_今天的中国移动，已经_140314.mp4 (codec: h264)
Done: downloads/...mp4 (7.9M, ISO Media, MP4 Base Media v1 ...)
Author: 白犀牛通信
Codec: h264
```

## 示例 2：下载 403

1. 不要复用旧直链
2. 重新调用解析 API
3. 确保带 `Referer: https://weixin.qq.com/`
4. 立即下载

## 示例 3：用户指定输出目录

```bash
bash {baseDir}/scripts/download.sh "https://weixin.qq.com/sph/XXXX" "/Users/me/Videos"
```
