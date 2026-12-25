@echo off
chcp 65001 >nul
cd /d "%~dp0"

if not exist "config\go2rtc.yaml" (
  echo [!] 未找到 config\go2rtc.yaml
  echo     先复制一份示例再改：
  echo         copy config\go2rtc.example.yaml config\go2rtc.yaml
  echo     在 api: 段确认 static_dir: "www"，并填好 xiaomi: / streams:
  pause
  exit /b 1
)

start "" cmd /c "ping -n 3 127.0.0.1 >nul & start http://localhost:1984/panel.html"
echo 启动 go2rtc-ptz.exe ... 面板地址: http://localhost:1984/panel.html
go2rtc-ptz.exe -config "config\go2rtc.yaml"
pause
