# 小米 C500 Pro 控制面板 + 带云台 API 的 go2rtc（Docker 版）
#
# 两阶段构建，仓库里不放二进制：
#   1) build   —— 拉取上游 PTZ 分支的固定 commit，编译出静态 go2rtc（带 /api/xiaomi/motor*）
#   2) runtime —— Alpine + ffmpeg + 面板页面 + 上一步编译出的二进制
#
# 用法：docker compose up -d --build
#
# 国内网络构建慢/拉不动时可以覆盖构建参数：
#   docker compose build --build-arg GOPROXY=https://goproxy.cn,direct
#   docker compose build --build-arg GO2RTC_REPO=https://gitclone.com/github.com/DogukanK/go2rtc.git
#   docker compose build --build-arg GO_BASE_IMAGE=golang:1.27.5-alpine   # 换镜像源前缀亦可
#
ARG GO_BASE_IMAGE=golang:1.27.5-alpine

# ---------- 构建阶段 ----------
FROM ${GO_BASE_IMAGE} AS build

ARG GO2RTC_REPO=https://github.com/DogukanK/go2rtc.git
# 固定 commit：feat/xiaomi-ptz-presets 分支 1f04930（完整 SHA，可按 commit 浅拉取）
ARG GO2RTC_REF=1f049306fc79efed9bbb1f041024e2f0e86b415e
ARG GOPROXY=https://proxy.golang.org,direct

RUN apk add --no-cache git ca-certificates

WORKDIR /src
RUN git init -q \
 && git remote add origin "${GO2RTC_REPO}" \
 && git fetch -q --depth 1 origin "${GO2RTC_REF}" \
 && git checkout -q FETCH_HEAD

ENV CGO_ENABLED=0 \
    GOPROXY=${GOPROXY}
RUN go build -ldflags="-s -w" -trimpath -o /out/go2rtc .

# ---------- 运行阶段 ----------
FROM alpine:3.20

# ffmpeg：go2rtc.yaml 里的 ffmpeg: 源（转码 / 降分辨率）需要它
# ca-certificates：访问小米云 API；tzdata：日志时间
RUN apk add --no-cache ffmpeg ca-certificates tzdata

WORKDIR /app

COPY --from=build /out/go2rtc /app/go2rtc
COPY www/ /app/www/
COPY docker/go2rtc.override.yaml /app/go2rtc.override.yaml

# 配置目录：容器里固定是 /app/config，宿主机 ./config 挂载到这里（两边路径一致）
# 镜像里只建空目录，真实 go2rtc.yaml 不进镜像，由 compose 运行时挂载
RUN mkdir -p /app/config

ENV TZ=Asia/Shanghai

# 1984 面板 / API，8553 RTSP 输出，8555 WebRTC（tcp + udp）
EXPOSE 1984 8553 8555/tcp 8555/udp

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:1984/api/streams || exit 1

# 第一个 -config：宿主机项目目录挂载到 /app/config 后的 go2rtc.yaml
#                （预置位、xiaomi token 都写回这个文件，所以必须可写；
#                 文件不存在时 go2rtc 以空配置启动，add.html 登录后会自动创建它）
# 第二个 -config：容器专用覆盖，只负责 WebRTC candidates，
#                 可用 WEBRTC_CANDIDATES 环境变量改（见 docker-compose.yml）
ENTRYPOINT ["/app/go2rtc", "-config", "/app/config/go2rtc.yaml", "-config", "/app/go2rtc.override.yaml"]
