# 第三方组件与许可

本仓库自身代码以 MIT 许可发布（见 `LICENSE`），并包含/依赖以下第三方作品：

## go2rtc

- 项目：https://github.com/AlexxIT/go2rtc
- 许可：MIT License，Copyright (c) 2022 Alexey Khit
- 使用方式：
  - `www/` 下除 `panel.html` 外的页面与脚本（`index.html`、`add.html`、`config.html`、`webrtc-mic.html`、`video-rtc.js` 等）来自 go2rtc 仓库；
  - 运行时二进制由 `Dockerfile` / `scripts/build.sh` / GitHub Actions 从下述分支源码编译，仓库本身不分发二进制。
- MIT 许可全文：

```
MIT License

Copyright (c) 2022 Alexey Khit

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 小米云台补丁（xiaomi motor / position / presets）

- 上游 PR：[AlexxIT/go2rtc#2531](https://github.com/AlexxIT/go2rtc/pull/2531)、[#2893](https://github.com/AlexxIT/go2rtc/pull/2893)
- 编译所用分支：[DogukanK/go2rtc@feat/xiaomi-ptz-presets](https://github.com/DogukanK/go2rtc/tree/feat/xiaomi-ptz-presets)，固定 commit `1f049306fc79efed9bbb1f041024e2f0e86b415e`
- 许可：随 go2rtc，MIT
- 说明：以上 PR 尚未合并进 go2rtc 官方主线，本项目只做编译与配套控制面板，不代表上游立场。
