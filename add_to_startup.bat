@echo off
chcp 65001 >nul
echo 正在設定開機自動啟動...

:: 取得目前目錄下的 silent_run.vbs 路徑
set SCRIPT_PATH=%~dp0silent_run.vbs

:: 建立捷徑到 Windows 啟動資料夾 (Startup folder)
powershell -Command "$s=(New-Object -COM WScript.Shell).CreateShortcut('%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\PCMonitor.lnk');$s.TargetPath='%SCRIPT_PATH%';$s.Save()"

echo.
echo 設定完成！
echo 程式已加入開機啟動清單。下次登入 Windows 時，它將在背景自動執行，且「完全不會」出現任何視窗。
echo.
echo 若要測試效果，您可以點擊 silent_run.vbs，服務就會安靜地啟動。
pause
