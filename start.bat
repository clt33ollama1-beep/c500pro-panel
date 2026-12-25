@echo off
chcp 65001 >nul
cd /d "%~dp0"

if not exist "go2rtc.yaml" (
  echo [!] 未找到 go2rtc.yaml
  echo     请把你现有的 go2rtc.yaml 复制到本目录，并在 api: 段加上：
  echo         static_dir: "www"
  echo     参考 go2rtc.example.yaml
  pause
  exit /b 1
)

start "" cmd /c "ping -n 3 127.0.0.1 >nul & start http://localhost:1984/panel.html"
echo 启动 go2rtc-ptz.exe ... 面板地址: http://localhost:1984/panel.html
go2rtc-ptz.exe
pause
