#!/usr/bin/env bash
# 本地编译带云台 API 的 go2rtc，输出到 dist/
#
# 需要：git、Go 1.26+（上游 go.mod 要求 go 1.26.0；推荐 1.27.x）
# 用法：
#   scripts/build.sh            # 全部：Windows exe + Linux amd64 + Linux arm64
#   scripts/build.sh windows    # 只编 Windows exe
#   scripts/build.sh linux      # 只编 Linux（amd64 + arm64）
#
# 可用环境变量覆盖上游来源（国内网络）：
#   GO2RTC_REPO=https://.../DogukanK/go2rtc.git
#   GO2RTC_REF=<commit sha 或分支名>
#   GOPROXY=https://goproxy.cn,direct
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GO2RTC_REPO="${GO2RTC_REPO:-https://github.com/DogukanK/go2rtc.git}"
GO2RTC_REF="${GO2RTC_REF:-1f049306fc79efed9bbb1f041024e2f0e86b415e}"
SRC="$ROOT/build/go2rtc"
DIST="$ROOT/dist"
TARGET="${1:-all}"

command -v go >/dev/null 2>&1 || { echo "[!] 需要 Go 1.26+：https://go.dev/dl/"; exit 1; }
command -v git >/dev/null 2>&1 || { echo "[!] 需要 git"; exit 1; }

if [ ! -d "$SRC/.git" ]; then
  echo ">> 拉取 go2rtc 源码（$GO2RTC_REF）"
  mkdir -p "$SRC"
  git -C "$SRC" init -q
  git -C "$SRC" remote add origin "$GO2RTC_REPO" 2>/dev/null || git -C "$SRC" remote set-url origin "$GO2RTC_REPO"
  git -C "$SRC" fetch -q --depth 1 origin "$GO2RTC_REF"
  git -C "$SRC" checkout -q FETCH_HEAD
fi

build() { # $1=goos $2=goarch $3=输出文件名
  echo ">> 编译 dist/$3（$1/$2）"
  mkdir -p "$DIST"
  (cd "$SRC" && CGO_ENABLED=0 GOOS="$1" GOARCH="$2" \
    go build -ldflags="-s -w" -trimpath -o "$DIST/$3" .)
}

case "$TARGET" in
  windows)
    build windows amd64 go2rtc-ptz.exe
    ;;
  linux)
    build linux amd64 go2rtc-ptz-linux-amd64
    build linux arm64 go2rtc-ptz-linux-arm64
    ;;
  all)
    build windows amd64 go2rtc-ptz.exe
    build linux amd64 go2rtc-ptz-linux-amd64
    build linux arm64 go2rtc-ptz-linux-arm64
    ;;
  *)
    echo "未知目标：$TARGET（可选 windows / linux / all）"
    exit 1
    ;;
esac

echo
echo "完成，产物在 $DIST："
ls -lh "$DIST"
