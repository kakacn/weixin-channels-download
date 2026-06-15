#!/usr/bin/env bash
# Download WeChat Channels video from a share URL.
# Usage: download.sh <share_url> [output_dir]
# Requires: curl, jq, file

set -euo pipefail

SHARE_URL="${1:?Usage: download.sh <share_url> [output_dir]}"
OUTPUT_DIR="${2:-downloads}"
API="https://sph.litao.workers.dev/api/fetch_video_profile"
MIN_BYTES=102400

for cmd in curl jq file; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Error: $cmd is required" >&2; exit 1; }
done

mkdir -p "$OUTPUT_DIR"

echo "Parsing: $SHARE_URL"
RESP=$(curl -sS -m 60 -X POST "$API" \
  -H "Content-Type: application/json" \
  -d "{\"url\":\"$SHARE_URL\"}")

ERR_CODE=$(echo "$RESP" | jq -r '.errCode // empty')
if [[ -n "$ERR_CODE" && "$ERR_CODE" != "0" ]]; then
  echo "API error: $(echo "$RESP" | jq -r '.errMsg // .error // "unknown"')" >&2
  exit 1
fi

pick_url() {
  local field="$1"
  echo "$RESP" | jq -r --arg f "$field" '.data.feedInfo[$f].videoUrl // empty'
}

CODEC="h264"
VIDEO_URL=$(pick_url "h264VideoInfo")
if [[ -z "$VIDEO_URL" ]]; then
  VIDEO_URL=$(echo "$RESP" | jq -r '.data.feedInfo.videoUrl // empty')
  CODEC="default"
fi
if [[ -z "$VIDEO_URL" ]]; then
  VIDEO_URL=$(pick_url "h265VideoInfo")
  CODEC="h265"
fi

if [[ -z "$VIDEO_URL" ]]; then
  echo "Error: no video URL in API response" >&2
  exit 1
fi

AUTHOR=$(echo "$RESP" | jq -r '.data.authorInfo.nickname // "视频号"')
DESC=$(echo "$RESP" | jq -r '.data.feedInfo.description // ""')
CREATETIME=$(echo "$RESP" | jq -r '.data.feedInfo.createtime // ""')

sanitize() {
  echo "$1" | tr -d '\n' | sed 's/[\\/:*?"<>|]//g' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | cut -c1-30
}

SAFE_AUTHOR=$(sanitize "$AUTHOR")
SAFE_DESC=$(sanitize "$DESC")

if [[ -n "$SAFE_DESC" ]]; then
  BASENAME="${SAFE_AUTHOR}_${SAFE_DESC}"
elif [[ -n "$CREATETIME" && "$CREATETIME" != "null" ]]; then
  BASENAME="${SAFE_AUTHOR}_$(date -r "$CREATETIME" '+%Y%m%d_%H%M%S' 2>/dev/null || echo "$CREATETIME")"
else
  BASENAME="${SAFE_AUTHOR}_video"
fi

OUTPUT="$OUTPUT_DIR/${BASENAME}.mp4"
if [[ -e "$OUTPUT" ]]; then
  OUTPUT="$OUTPUT_DIR/${BASENAME}_$(date '+%H%M%S').mp4"
fi

echo "Downloading to: $OUTPUT (codec: $CODEC)"
curl -fsSL \
  -A "Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15" \
  -H "Referer: https://weixin.qq.com/" \
  -o "$OUTPUT" \
  "$VIDEO_URL"

BYTES=$(wc -c < "$OUTPUT" | tr -d ' ')
if [[ "$BYTES" -lt "$MIN_BYTES" ]]; then
  echo "Error: downloaded file too small (${BYTES} bytes), link may have expired" >&2
  rm -f "$OUTPUT"
  exit 1
fi

SIZE=$(ls -lh "$OUTPUT" | awk '{print $5}')
TYPE=$(file -b "$OUTPUT")

if [[ "$TYPE" != *"MP4"* && "$TYPE" != *"ISO Media"* ]]; then
  echo "Error: output is not MP4 ($TYPE)" >&2
  exit 1
fi

echo "Done: $OUTPUT ($SIZE, $TYPE)"
echo "Author: $AUTHOR"
echo "Codec: $CODEC"
if [[ -n "$DESC" ]]; then
  echo "Description: $(echo "$DESC" | cut -c1-120)..."
fi
