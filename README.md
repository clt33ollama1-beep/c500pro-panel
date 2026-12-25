# 小米 C500 Pro（chuangmi.camera.061a03）本地控制台

给你的小米 C500 Pro（米家 / go2rtc `xiaomi://` 源）加一个本地网页控制面板：**云台方向控制 + 对讲（摄像头扬声器）**，和 go2rtc 画面同页显示，全部局域网本地，不依赖米家 App。

> 背景：go2rtc 官方版只支持小米摄像头的**取流 + 双向语音**，没有云台接口。云台命令（MISS 通道 `0x112` 电机指令）来自 go2rtc 社区两个尚未合并的 PR（[#2531](https://github.com/AlexxIT/go2rtc/pull/2531) + [#2893](https://github.com/AlexxIT/go2rtc/pull/2893)），本项目基于 `DogukanK/go2rtc@feat/xiaomi-ptz-presets`（固定 commit `1f04930`，版本号 `1.10.0+dev.1f04930`）编译带云台 API 的 go2rtc，并配一个网页控制面板。**仓库不提交编译好的二进制**，用 Release、`scripts/build.sh` 或 Docker 构建获取（见下）。

- 仓库地址：<https://github.com/clt33ollama1-beep/c500pro-panel>
- 下载可执行文件：<https://github.com/clt33ollama1-beep/c500pro-panel/releases>
- 克隆：`git clone https://github.com/clt33ollama1-beep/c500pro-panel.git`

## 目录内容

| 文件 | 作用 |
|---|---|
| `www/panel.html` | 控制面板页面（纯静态，单文件，本项目主体） |
| `www/` 其余文件 | go2rtc 自带网页（`config.html`、`add.html`、`webrtc-mic.html` 等），来自上游 go2rtc |
| `start.bat` | Windows 双击启动并自动打开面板（用 `-config config\go2rtc.yaml` 启动，需先把 `go2rtc-ptz.exe` 放到本目录） |
| `config/go2rtc.example.yaml` | 配置示例；复制为 `config/go2rtc.yaml` 后填写 |
| `config/go2rtc.yaml` | 你的真实配置（xiaomi token、streams、预置位），不入库；`start.bat` 和 Docker 都读这个文件 |
| `docker/go2rtc.override.yaml` | 容器专用覆盖配置（只管 WebRTC 候选地址，可用环境变量改） |
| `Dockerfile` | 两阶段镜像：从固定 commit 编译 go2rtc-ptz → Alpine + ffmpeg 运行时 |
| `docker-compose.yml` | 默认编排（端口映射，Windows / macOS Docker Desktop 用） |
| `docker-compose.host.yml` | host 网络编排（Linux / NAS 推荐） |
| `scripts/build.sh` | 本地编译 Windows exe / Linux amd64 / arm64 到 `dist/` |
| `.env.example` | Docker 构建参数 / 候选地址的本地覆盖示例（复制为 `.env`，已被忽略） |
| `.github/workflows/build.yml` | CI：三平台编译、打 `v*` 标签自动发 Release、校验 Docker 构建 |
| `LICENSE`、`THIRD_PARTY_NOTICES.md` | MIT 许可与第三方致谢（go2rtc，MIT） |
| `.gitignore`、`.dockerignore` | 排除真实 `go2rtc.yaml`（含 token）和编译产物 |

## 获取可执行文件（三选一）

仓库**不提交二进制**（`*.exe`、`go2rtc-ptz-linux-*`、`dist/` 都在 `.gitignore` 里），按你的用法挑一种：

1. **GitHub Releases / Actions 产物（Windows 用户最省事）**
   - 直接到 [Releases](https://github.com/clt33ollama1-beep/c500pro-panel/releases) 下载最新版本的 `go2rtc-ptz.exe`（以及两个 Linux 版）；
   - 仓库打 `v*` 标签（如 `git tag v1.0.0 && git push --tags`）后，Actions 会自动把三个二进制挂到 Release；
   - 还没打标签也可以：仓库 **Actions → build → Run workflow** 手动跑一次，在 run 页面的 **Artifacts** 里下载三个包；
   - 下载 `go2rtc-ptz.exe` 放到本目录，双击 `start.bat` 即可。

2. **本地编译（需要 git + Go 1.26+）**

   ```bash
   scripts/build.sh            # 全部：Windows exe + Linux amd64 + Linux arm64 → dist/
   scripts/build.sh windows    # 只编 Windows exe
   scripts/build.sh linux      # 只编 Linux（amd64 + arm64）
   ```

   产物在 `dist/`，把 `dist/go2rtc-ptz.exe` 复制到本目录（与 `start.bat` 同级）。国内网络可覆盖：`GO2RTC_REPO=... GOPROXY=https://goproxy.cn,direct scripts/build.sh`。

3. **Docker**：不用单独准备 exe，`docker compose up -d --build` 会在镜像构建阶段从同一 commit 编译（见「Docker 运行」）。

> 编译来源固定为 `DogukanK/go2rtc@feat/xiaomi-ptz-presets` 的 commit `1f049306fc79efed9bbb1f041024e2f0e86b415e`；云台 API 来自上述未合并 PR，C500 Pro 上属"大概率可用、未真机验证"。

## 准备工作（首次必做）

go2rtc 的 `xiaomi://` 源要能取流，先得在 go2rtc 里**登录你的小米账号**并**从账号下读出摄像头的 DID / 型号 / IP**。这一步只需要做一次（token 失效时重做）。如果你已经有能出画面的 `config/go2rtc.yaml`，可直接跳到「三步用起来」。

### 0. 先确认这些前提

| 项 | 要求 |
|---|---|
| 小米账号 | 就是米家 App 登录的那个账号（小米 ID / 手机号 / 邮箱都能登）；记下账号所属**地区**（米家 App → 我的 → 设置 → 地区），后面要选，选错设备列表为空 |
| 摄像头 | 已在米家 App 配网、**在线**、能看画面，且**没有被删除**（删除后 DID/token 关系失效） |
| 网络 | 跑 go2rtc 的电脑/服务器必须和摄像头**在同一局域网**（同一路由器/同一网段，不能跨 VLAN/访客网络）——小米 P2P 只做本地连接 |
| 外网 | 跑 go2rtc 的机器要能上外网：**每次连接摄像头都要用账号 token 向小米云换取加密密钥**，断网取不到流 |
| 防火墙 | 允许 go2rtc 入站（小米 P2P 的 UDP 回包）和 1984 端口；Windows 首次运行弹出防火墙提示时勾选「专用网络」允许 |
| 型号支持 | 摄像头型号要在 go2rtc 支持列表里；C500 Pro 是 `chuangmi.camera.061a03`（cs2 / miss 协议，已支持） |

### 1. 在 go2rtc 里登录小米账号（拿 token）

> 还没有配置文件的话，先把示例复制一份（示例里已写好 `api.listen` 和 `static_dir`）：
> `copy config\go2rtc.example.yaml config\go2rtc.yaml`（Linux/macOS：`cp config/go2rtc.example.yaml config/go2rtc.yaml`）。
> Docker 用户可以跳过这步，容器缺文件也能以空配置启动。

1. 先启动 go2rtc（`start.bat`，或 `go2rtc-ptz.exe -config config\go2rtc.yaml`），Chrome 打开 **http://localhost:1984/add.html**。
2. 点页面里的 **Xiaomi** 按钮，出现登录表单。
3. 填 **username**（小米账号，不是米家昵称）和 **password**，点 **login**。
4. 多数情况会要求二次验证，按页面提示填：
   - 出现图形验证码 → 填图片里的字符，点 **send**；
   - 或者页面显示一个邮箱/手机号（`verify_email` / `verify_phone`）→ 去收小米发来的验证码填进去，点 **send**。
5. 弹出 `OK` 即登录成功。go2rtc 会**自动**把账号写进 `config/go2rtc.yaml`：

   ```yaml
   xiaomi:
     "1234567890": V1:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx...
   ```

   - 冒号左边是小米账号的 **userID**（一串数字），右边是 **token**（`V1:` 开头的一长串）。
   - 这个 token 等价于账号登录态，**不要外传、不要提交到 git**（`.gitignore` 和 `.dockerignore` 都已排除 `config/go2rtc.yaml`）。
   - 以后 token 失效（改密码、退出登录、风控）时，回到这一步重新登录即可覆盖旧值，其他配置不用动。

### 2. 读出设备信息（DID / model / IP）

还在 `add.html` 的 Xiaomi 区域，登录表单下面还有一组下拉框：

1. 账号下拉（`xiaomi-id`）选刚登录的 userID；
2. **地区下拉**选账号所属地区（`cn` 中国、`sg` 新加坡、`de` 欧洲、`us` 美国、`i2` 印度、`ru` 俄罗斯、`tw` 中国台湾）——**必须和米家 App 账号地区一致**，否则查不到设备；
3. 点 **load devices**，下面的表格会列出账号下所有摄像头（只列 model 含 `.camera.` / `.cateye.` / `.feeder.` 的设备），每行给出：

   | 列 | 含义 | 例 |
   |---|---|---|
   | `name` | 米家 App 里的设备名 | 客厅摄像头 |
   | `info` | 小米云记录的局域网地址和 MAC | `ip: 192.168.1.123, mac: AA:BB:...` |
   | `url` | **完整流地址，直接复制** | `xiaomi://1234567890:sg@192.168.1.123?did=9876543210&model=chuangmi.camera.061a03` |

4. 把 `url` 整条复制到 `config/go2rtc.yaml` 的 `streams:` 下，起个流名（面板右上角下拉框显示的就是流名）：

   ```yaml
   streams:
     xiaomi_1: xiaomi://1234567890:sg@192.168.1.123?did=9876543210&model=chuangmi.camera.061a03
   ```

   如果浏览器画面黑屏（摄像头是 H.265），把这条流改成双源写法、用 ffmpeg 转 H.264（`ffmpeg:` 后面写本流自己的名字 `xiaomi_1`，不要另建辅助流），完整写法见下面「已连接但画面黑屏（H.265 → H.264 转码）」和 `config/go2rtc.example.yaml`。

**表格里 IP 不对或为空怎么办**：`info` 里的 IP 是小米云记的 `localip`，可能过期。去路由器 DHCP 客户端列表找主机名形如 `chuangmi_camera_xxxx` 的那条（或米家 App → 摄像头 → 设备信息），把 `url` 里 `@` 后面的 IP 换成真实的。**强烈建议在路由器里给摄像头做 DHCP 静态绑定**（比如固定 `192.168.1.123`），否则 IP 一变，流地址和面板都得跟着改。

**表格里没有你的摄像头**：依次检查 ① 地区选错（最常见）；② 摄像头不在线或已被删除；③ 型号不在 go2rtc 支持列表；④ 登录的账号不是绑定这台摄像头的那个。型号可以在米家 App → 摄像头 → 右上角设置 → 设备信息 → 设备型号 里核对（C500 Pro 应显示 `chuangmi.camera.061a03`）。

### 3. 先验证流能出画面，再开面板

- 浏览器打开 `http://localhost:1984/webrtc.html?src=xiaomi_1`（或 `stream.html?src=xiaomi_1`），能出画面说明 token、DID、IP 都对了；
- 或 VLC 打开 `rtsp://admin:密码@localhost:8553/xiaomi_1`（RTSP 账号密码在 `config/go2rtc.yaml` 的 `rtsp:` 段）；
- 然后打开 `http://localhost:1984/panel.html`，右上角选流即可。

### 关于「小米账号过期」的实话

go2rtc 的 xiaomi 源**不是完全脱云**的：每次连接都要用账号 token 向小米云换密钥，所以账号被风控/冻结/注销时，go2rtc 和面板也会跟着失效（表现通常是画面连不上、日志里小米鉴权报错），重走第 1 步重新登录一般能恢复。面板 + 本地化的意义是**看画面、控云台、对讲不再经过米家 App**，但账号层要保住：别删设备、别频繁改密码、别多设备频繁异地登录。如果账号实在保不住，就得换账号重新登录，或换一台原生支持 RTSP/ONVIF 的摄像头（不依赖厂商账号）。

## 三步用起来

1. **把你现有的 `go2rtc.yaml` 复制到 `config/` 目录**（即 `config/go2rtc.yaml`，里面已有 `xiaomi:` 账号 token 和 `streams:`，保持原样；还没有这个文件就先复制 `config/go2rtc.example.yaml`，或按上一节「准备工作」生成），然后在 `api:` 段加一行：

   ```yaml
   api:
     listen: ":1984"
     static_dir: "www"
   ```

   如果原来没有 `api:` 段，就整段加上。`static_dir` 是相对路径，相对启动时的工作目录——用 `start.bat` 启动时工作目录是本目录（项目根），正好指向 `www/`；手动在别处启动就写绝对路径（如 `"C:/tools/c500pro-panel/www"`）。

2. **双击 `start.bat`**（它等价于 `go2rtc-ptz.exe -config config\go2rtc.yaml`；这个 exe 不在仓库里，先按上一节「获取可执行文件」拿到并放到本目录）。

3. Chrome 打开 **http://localhost:1984/panel.html** 。

> 面板必须用 `http://localhost` 打开（不要用 `127.0.0.1` 之外的 IP），否则浏览器会禁用麦克风，"按住说话"用不了。

## Docker 运行

镜像分两阶段构建：构建阶段从固定 commit 编译带云台 API 的 go2rtc（仓库不提交二进制，镜像里也不放本地 exe）；运行阶段是 Alpine + ffmpeg（你配置里 `ffmpeg:` 转码源要用）+ `www/` 面板页面 + 编译好的静态二进制。**真实的 `go2rtc.yaml` 不打进镜像**，运行时把宿主机 `./config` 挂到容器 `/app/config`，两边路径一致。

### 方式一：Docker Desktop（Windows / macOS）—— 端口映射

```bash
cd c500pro-panel
docker compose up -d --build      # 首次构建约 2~5 分钟：拉镜像 + 拉上游源码 + 编 Go + 装 ffmpeg

# 国内网络慢/拉不动时，可覆盖构建参数（任选）：
# docker compose build --build-arg GOPROXY=https://goproxy.cn,direct
# docker compose build --build-arg GO2RTC_REPO=https://gitclone.com/github.com/DogukanK/go2rtc.git
# docker compose build --build-arg GO_BASE_IMAGE=<你的镜像源>/golang:1.27.5-alpine
# 或者把 .env.example 复制成 .env，在里面填 GOPROXY / GO2RTC_REPO / GO_BASE_IMAGE，compose 会自动读取
```

然后 Chrome 打开 **http://localhost:1984/panel.html** 。

> 还没登录过小米账号的话，先在同一个地址打开 **http://localhost:1984/add.html** 按「准备工作」走一遍：容器里同样能登录，写回的 `xiaomi:` token 会落在 `./config/go2rtc.yaml` 里（文件不存在会自动创建），立即生效。

`docker-compose.yml` 里做了这些事：

| 项 | 值 | 说明 |
|---|---|---|
| 端口 | `1984`、`8553`、`8555/tcp`、`8555/udp` | 面板/API、RTSP 输出、WebRTC |
| 挂载 | `./config → /app/config` | 配置目录（`config/` 已在仓库里，挂载两边路径一致）。`config/go2rtc.yaml` 的读写都在这里，**必须可写**（token、预置位要写回） |
| 挂载 | `./www → /app/www`（只读） | 改 `panel.html` 刷新即生效，不用重新 build |
| 环境变量 | `WEBRTC_CANDIDATES` | 浏览器拿到的 WebRTC 候选地址，见下 |
| 启动参数 | `-config /app/config/go2rtc.yaml -config /app/go2rtc.override.yaml` | 第二个配置只覆盖 `webrtc.candidates` |

> **为什么是「`./config` 目录 → `/app/config`」**
> - 配置统一放在 `config/` 下，宿主机 `./config/go2rtc.yaml` 和容器里 `/app/config/go2rtc.yaml` 一一对应，找文件不用猜；
> - 挂的是**目录**而不是单个文件：单挂 `./go2rtc.yaml` 时，如果宿主机上还没有这个文件（刚克隆仓库就是这样，它被 `.gitignore` 排除），Docker Desktop 会自作主张建一个**同名文件夹**，容器里读不到配置也写不进去；挂目录则宿主机路径永远存在，仓库里已跟踪的 `config/` 保证它一开始就在；
> - `config/go2rtc.yaml` 缺失时 go2rtc 以空配置启动，在 `add.html` 登录小米账号（或保存预置位）时自动**新建** `./config/go2rtc.yaml`。

**关于 `WEBRTC_CANDIDATES`（最容易踩的坑）**：容器里的 IP 是 `172.x`，浏览器连不上，go2rtc 会自动把这类 Docker 网段候选过滤掉，所以候选地址必须显式给。默认**不设**这个环境变量，使用覆盖配置里的默认值 `["127.0.0.1:8555","stun:8555"]`（本机用 `http://localhost:1984/panel.html` 能看；对讲也要求 localhost）。

要让局域网里的手机 / 别的电脑也能看画面，在 `docker-compose.yml` 的 `environment:` 里加一行（IP 用 `ipconfig` 看宿主机 IPv4）：

```yaml
environment:
  WEBRTC_CANDIDATES: '["192.168.1.100:8555","stun:8555"]'
```

改完 `docker compose up -d` 重建容器即可。注意这是 **YAML 列表写法**。

> ⚠ **不要写成 `[]`**：go2rtc 会把配置里用到的环境变量值登记成「敏感值」，在日志和 `/api/streams` 响应里替换成 `***`。`[]` 太短，会把响应里所有 `[]` 都替换掉（例如 `"consumers":[]` → `"consumers":***`），JSON 直接损坏，面板报 `读取流列表失败：Unexpected token '*' ... is not valid JSON`。想要「不写死候选、自动探测网卡」（host 模式）请用空字符串 `""`，或者干脆不设这个变量。

> `config/go2rtc.yaml` 里要保留 `api.static_dir: "www"` 和 `api.listen: ":1984"`（`static_dir` 相对工作目录 `/app`，正好指向 `/app/www`）；`webrtc.candidates` 不用写进 yaml，由覆盖配置接管。

> **从旧版编排升级过来的清理步骤**（旧版把 `go2rtc.yaml` 放在项目根目录）：
>
> ```bash
> docker compose down
> # 情况 A：根目录的 go2rtc.yaml 是之前 Docker 误建的空文件夹 → 删掉（非空就先看里面有什么，别硬删）
> rmdir go2rtc.yaml
> # 情况 B：根目录有真正的 go2rtc.yaml 文件 → 挪进 config/
> mkdir -p config && mv go2rtc.yaml config/go2rtc.yaml
> # 情况 C：都没有 → 从示例开始
> cp config/go2rtc.example.yaml config/go2rtc.yaml
> docker compose up -d
> ```

### 方式二：Linux / NAS —— host 网络（推荐）

```bash
docker compose -f docker-compose.host.yml up -d --build
```

`network_mode: host` 下容器直接用宿主机网卡，免端口映射、WebRTC 自动拿宿主机 IP（`WEBRTC_CANDIDATES: "[]"`），本机和局域网设备都能连。**Docker Desktop for Windows/macOS 不支持 host 网络，请用方式一。**

### 常用命令

```bash
docker compose logs -f            # 看日志（云台报错、小米连接问题都在这）
docker compose restart            # 重启
docker compose down               # 停止并删除容器（yaml 和预置位不受影响）
docker compose up -d --build      # 改过 Dockerfile / 升级二进制后重建
```

### 容器里已知的差异

- 对讲仍然只能在本机用 `http://localhost:1984/panel.html`（浏览器麦克风权限要求安全上下文），容器方式不改变这一点；手机/别的电脑只能看画面、控云台。
- 小米 P2P 走 UDP 出站，容器默认桥接网络可以正常工作；如果日志里一直连不上摄像头，先确认容器能到 `192.168.1.123`（`docker compose exec c500pro-panel ping -c 2 192.168.1.123`），或者直接换方式二 host 网络。
- 镜像以 root 运行（需要往挂载进来的 `config/` 目录里写 `go2rtc.yaml`）。只在本机用可以不管；多用户宿主机可自行加 `user:` 并确保 `config/` 对该 UID 可写。
- 构建阶段要联网：拉 `golang:1.27.5-alpine` / `alpine:3.20` 镜像、从 GitHub 浅拉上游固定 commit、经 `GOPROXY` 下 Go 模块；构建完成后运行时不再需要源码，只需访问小米云和局域网。国内网络可加 `--build-arg`（见上）。
- 多架构：`docker buildx build --platform linux/arm64` 可直接出 ARM 镜像（Go 交叉编译，不依赖模拟）。
- 验证状态：多 `-config` 合并 + `${VAR}` 环境变量展开 + 候选地址返回已用原生二进制实测通过，compose 文件通过 `docker compose config` 校验；**镜像构建本身在开发环境没跑过**（当时 Docker 守护进程不可用），由 CI 的 `docker build` job 在 GitHub 上首次验证。

## 面板功能

| 区域 | 操作 | 调用的 go2rtc 接口 |
|---|---|---|
| 画面 | WebRTC 实时画面，自动重连；左下角「声音」开关监听；「重连」手动重连 | `ws://…/api/ws?src=<流>` |
| 云台方向 | ▲▼◀▶ **按住连续转**（每 420ms 一步），松开即停 | `POST /api/xiaomi/motor?src=<流>&operation=1..4`（1 左 2 右 3 上 4 下） |
| 位置读数 | 实时显示 水平 / 俯仰（刻度 1–101），每 2.5 秒刷新 | `GET /api/xiaomi/motor/position?src=<流>` |
| 校准 | 中间「校准」按钮，确认后云台自检归位 | `POST /api/xiaomi/motor/calibrate?src=<流>` |
| 对讲 | **按住说话**，松开停止；首次会弹麦克风授权 | WebRTC 重协商，把麦克风音频经 `xiaomi://` 反向通道送到摄像头扬声器 |
| 绝对定位 | 输入水平/俯仰（1–101）点「转到」 | `POST /api/xiaomi/motor/position?src=<流>&angle=&elevation=` |
| 预置位 | 保存当前角度为预置位 / 点击名称前往 / × 删除 | `GET|PUT|POST|DELETE /api/xiaomi/motor/presets?src=<流>&name=` |

- 右上角下拉框会自动列出 `go2rtc.yaml` 里的所有流，默认选第一个；也可以用 `panel.html?src=你的流名` 指定。
- 预置位保存在 `go2rtc.yaml` 的 `ptz_presets:` 段里（go2rtc 自动写回），所以 `go2rtc.yaml` 需要可写。
- 想从别的端口/别的页面调用，可加 `api: origin: "*"`，页面地址加 `?api=http://localhost:1984`。

## 对讲说明

- 浏览器只在**安全上下文**给麦克风权限：`http://localhost`、`https://` 可以，`http://192.168.x.x` 不行。所以对讲要在这台跑 go2rtc 的机器上用 `localhost` 打开；手机/别的电脑只能看画面和控制云台。
- 用的是 go2rtc 官方 `webrtc-mic.html` 同款方案（`audio` transceiver 从 `recvonly` 切 `sendrecv` 后重发 offer）。如果你只是想快速验证对讲，也可以直接打开 `http://localhost:1984/webrtc-mic.html?src=<流>` 点 Enable microphone，那是 go2rtc 自带页面。
- 建议戴耳机或离摄像头远一点，避免啸叫；面板已开启回声消除/降噪。

## 已知限制与风险（请先看）

- **非官方补丁**：PR 作者只在 `chuangmi.camera.029a02`（Mi 360 2K）和 `chuangmi.camera.046c04`（C200，cs2）上验证过云台。C500 Pro（`061a03`，同为 cs2 协议）**大概率可用但未经验证**——如果方向键没反应或位置读数一直 `–`，把 go2rtc 控制台日志（`log: level: debug`）发我，我帮你对。
- 位置刻度是摄像机自己的 1–101，不是角度；绝对定位是"一步一读位置"逼近，跨度大时可能要几十秒，期间按钮会置灰。
- 云台命令走的是视频已经占用的那条 P2P 会话，所以要先有画面（面板会自动保持流）；go2rtc 日志里出现 `no source with a motor` 说明该流不是 `xiaomi://` 源。
- 只在内网用，**不要把 1984/554/8555 端口映射到公网**；远程看请走 VPN（Tailscale / WireGuard）。
- 保留原版 go2rtc 配置就能随时切回官方版（官方版没有 `/api/xiaomi/motor*` 接口，面板的云台部分会报错，画面和对讲不受影响）。

## 排障

| 现象 | 处理 |
|---|---|
| 面板显示「go2rtc 未响应」 | 确认 `go2rtc-ptz.exe` 在跑、端口 1984 没被占用；`static_dir` 是否指向本目录 `www` |
| `add.html` 登录小米账号报错 | 账号密码确认是小米账号；需要验证码时按页面提示填完再点 send；多次失败先等几分钟或换网络再试 |
| `load devices` 表格为空 | 地区选错（要和米家 App 账号地区一致）；摄像头离线或已从米家删除；账号不是绑定设备那个 |
| 有设备但 IP 是 `0.0.0.0`/连不上 | 云端 `localip` 过期，换路由器 DHCP 列表里的真实 IP；并做 DHCP 静态绑定 |
| 画面黑屏/一直「连接中」 | 先用 `http://localhost:1984/` 自带页面或 `webrtc.html?src=<流>` 验证流本身正常；确认流名选对 |
| 状态显示「已连接」但画面全黑 | 最常见：摄像头输出 **H.265**，Chrome/Edge 的 WebRTC 解不了 H.265（go2rtc 自带页面能看是因为它回退到 MSE）。面板 8 秒后会在底部按 WebRTC 统计提示原因；按下面「已连接但画面黑屏」用 ffmpeg 把视频转成 H.264（`ffmpeg:` 源要写本流自己的名字） |
| 提示「已连接但 go2rtc 没发来任何视频数据」 | 远端 SDP 列了编码但一个视频包都没收到：go2rtc 里没有视频源在出帧。看 `/api/streams?src=<流>`：`ffmpeg:` 源那条如果没有 `receivers`/`bytes`，就是转码源没启动——常见是 `ffmpeg:` 指向了不存在的流名（应写本流自己的名字），或运行机器上 `ffmpeg` 不在 PATH |
| 日志里小米鉴权失败/`invalid token` | token 过期或被风控：打开 `add.html` 重新登录小米账号（覆盖 `xiaomi:` 段），再重启 go2rtc |
| 小米流偶发连不上 | 确认运行机器能上外网（换密钥要联网）、和摄像头同网段、防火墙允许 go2rtc 入站 UDP；必要时 `log: level: debug` 看 `[xiaomi]` 日志 |
| 云台提示 `stream not found` | 面板选的流名在 `go2rtc.yaml` 里不存在，右上角重新选 |
| 云台提示 `no source with a motor` | 该流不是 `xiaomi://` 源（或 go2rtc 版本不对，用的是官方 exe） |
| 按住说话没反应 | 看地址栏是不是 `http://localhost:1984/...`；首次要点允许麦克风；查浏览器控制台是否报 `NotAllowedError` |
| 对讲对方听不到 | 先在 `webrtc-mic.html` 里验证；确认固件/机型支持反向音频（go2rtc 日志搜 `speaker`/`backchannel`） |
| Docker：面板能开但画面一直「连接中」 | `WEBRTC_CANDIDATES` 没配对：默认只有 `127.0.0.1`，换别的 IP/手机访问时要把宿主机局域网 IP 加进去，再 `docker compose up -d` 重建 |
| Docker：手机/别的电脑看不了，本机正常 | 同上；或者改用 `docker-compose.host.yml`（Linux） |
| 面板报 `读取流列表失败：Unexpected token '*' ... is not valid JSON` | `WEBRTC_CANDIDATES` 设成了 `"[]"`：go2rtc 脱敏时把 `/api/streams` 里的 `[]` 换成了 `***`。把它改成 `""`（自动探测）或局域网 IP 列表，或者删掉这个变量，再 `docker compose up -d` 重建。新版面板已能按流名兜底解析，但仍建议改掉 |
| Docker：`go2rtc.yaml` 是个文件夹 / 日志报 `is a directory` | 旧编排单挂文件时 Docker 自动建的。`docker compose down` → 删掉那个空文件夹 → `cp config/go2rtc.example.yaml config/go2rtc.yaml`（或把原来的 yaml 放进 `config/`）→ `docker compose up -d`。新版挂的是 `./config` 目录，不会再出现 |
| Docker：启动就退出 | `docker compose logs` 看是不是 yaml 语法错（`docker compose config` 可检查编排）；用新版挂载后配置文件不存在也会正常启动（空配置） |
| Docker：`docker compose up` 卡在构建 | 首次要拉 `golang` / `alpine` 镜像、拉上游源码、下 Go 模块；国内可配 Docker 镜像加速源，或按「Docker 运行」加 `--build-arg GOPROXY=...` / `GO2RTC_REPO=...` |

### 已连接但画面黑屏（H.265 → H.264 转码）

不少小米摄像头（包括 2K/2.5K 的 C500 Pro）主码流是 **H.265**。go2rtc 能把它转给 MSE（go2rtc 自带页面，依赖浏览器 HEVC 硬解）；但 **WebRTC 里多数浏览器（尤其 Edge / 没开 HEVC 的 Chrome）不支持 H.265**：协商时视频轨匹配不上，只剩音频轨，于是面板显示「已连接」、能控云台，画面却一直是黑的。

面板连上 8 秒后还没有画面，会读取 WebRTC 统计并在底部提示原因：
- 「**go2rtc 没发来任何视频数据**」→ 远端 SDP 虽然列了编码，但一个视频包都没收到，基本是 go2rtc 里没有可用的视频源在出帧（最常见：`ffmpeg:` 源指向了不存在的流名，转码源根本没启动）；
- 「**收到数据但解不出画面**」→ 视频包到了但解码失败（编码档次不支持或缺关键帧），点「重连」。

也可以在流运行时看 go2rtc 的 `/api/streams?src=<流>`：原始源 `receivers` 里 `codec_name` 是 `hevc` 就说明摄像头是 H.265；如果 `ffmpeg:` 源那一条没有 `receivers` / 没有 `bytes`，说明转码源没起来。

解决办法：一条流里放两个源，让 ffmpeg 把**本流**的原始 H.265 转成 H.264（只连摄像头一次），默认取 3K：

```yaml
streams:
  xiaomi_1:
    # 1) ffmpeg 源：引用本流自己的名字 xiaomi_1，把原始源的 H.265 转成 H.264
    #    （go2rtc 会自动跳过"自己引用自己"的递归，只把原始 xiaomi 源喂给 ffmpeg）
    # 2) 原始 xiaomi 源：subtype=3 取 3K，同时提供音频监听 + 「按住说话」的反向音频（ffmpeg 源不带反向音频）
    - "ffmpeg:xiaomi_1#video=-c:v libx264 -g 50 -profile:v high -level:v 5.1 -preset:v superfast -tune:v zerolatency -pix_fmt:v yuv420p"
    - "xiaomi://1234567890:sg@192.168.1.123?did=9876543210&model=chuangmi.camera.061a03&subtype=3"
```

几点说明：

- **分辨率（subtype）**：URL 末尾的 `&subtype=N` 选画质。C500 Pro（`chuangmi.camera.061a03`）实测：`subtype=1` → 848×480，`subtype=2` → 1920×1080（不写 subtype 时 go2rtc 的默认），`subtype=3`（4/5 同）→ **2960×1666（3K）**。其他型号的取值见 go2rtc 的 `internal/xiaomi/DEVICES.md`。
- **3K 要改 H.264 level**：go2rtc 内置的 `#video=h264` 参数写死了 `-level:v 4.1`，2960×1666 超出 level 4.1 的分辨率上限（x264 会警告 `frame MB size > level limit`）。所以 3K 时用自定义的 `#video=-c:v libx264 ... -level:v 5.1 ...`（`#video=` 后面不是内置名字时，整串会原样作为 ffmpeg 参数）；如果只需 1080p，直接用 `#video=h264#width=1920#height=1080` 即可。
- **性能**：3K `superfast` 转码约 0.5～1 个 CPU 核，WebRTC 局域网带宽约 4～6 Mbps。主机吃力时在 ffmpeg 行末尾加 `#width=1920#height=1080`（或 `#width=2304#height=1296`）降一档，或在 `#video=` 参数里换成硬件编码（如 `-c:v h264_vaapi`/`h264_nvenc`/`h264_qsv`）。
- `ffmpeg:` 后面写的必须是**本流自己的流名**（上面两处都是 `xiaomi_1`）。**不要**另建 `xiaomi_1g` 之类的辅助流再让 ffmpeg 去引用它——那样会再连一次摄像头（两条 P2P 连接），而且辅助流名漏定义时就会复现「已连接但没视频」：`/api/streams` 里 ffmpeg 源没有 `receivers`，面板只收到音频。
- 同一台摄像头**只保留一条流**：摄像头同一时间只允许一个会话，别把同一台摄像头写成 `xiaomi_1`、`xiaomi_2` 两条（会互相抢会话/多开连接）。
- 如果日志/`/api/streams` 显示 ffmpeg 源一直起不来，先确认运行机器上 `ffmpeg` 可用：Docker 镜像里已自带；Windows 原生运行需要 `ffmpeg` 在 PATH 里（`ffmpeg -version` 能跑）。
- 转码跑通后，面板左下角会显示分辨率与编码（3K 时应为 `2960×1666 · H.264`）。少数新版 Chrome 在 Windows 上支持 HEVC 硬解，可能直接走原始 H.265 也能出画面，但换浏览器（Edge 等）就黑屏，所以统一用转码流最稳。

## 许可与致谢

- 本项目代码以 **MIT** 许可发布，见 `LICENSE`。
- `www/` 下除 `panel.html` 外的页面与脚本来自 [AlexxIT/go2rtc](https://github.com/AlexxIT/go2rtc)（MIT，Copyright (c) 2022 Alexey Khit）；编译的二进制也来自其衍生分支。
- 云台指令来自 go2rtc 社区 PR [#2531](https://github.com/AlexxIT/go2rtc/pull/2531)、[#2893](https://github.com/AlexxIT/go2rtc/pull/2893)，编译用分支 [DogukanK/go2rtc@feat/xiaomi-ptz-presets](https://github.com/DogukanK/go2rtc/tree/feat/xiaomi-ptz-presets)。
- 详见 `THIRD_PARTY_NOTICES.md`。

> 非官方项目，与小米 / 米家、TP-Link、go2rtc 官方均无关联；使用需自行遵守小米账号与设备的相关条款。
