@echo off
chcp 65001 >nul
setlocal

echo ==========================================
echo       PC Monitor 反安裝 / 清除工具
echo ==========================================
echo.

:: 1. 移除開機啟動捷徑
set "STARTUP_SHORTCUT=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\PCMonitor.lnk"

echo [1/2] 檢查開機自動啟動設定...
if exist "%STARTUP_SHORTCUT%" (
    del "%STARTUP_SHORTCUT%"
    echo  - 已移除開機啟動捷徑。
) else (
    echo  - 未發現開機啟動捷徑，無需移除。
)

:: 2. 嘗試停止正在執行的程序 (如果有)
echo.
echo [2/2] 檢查服務是否正在執行...
tasklist /FI "IMAGENAME eq pythonw.exe" 2>NUL | find /I /N "pythonw.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo  - 發現 pythonw.exe 正在執行。
    echo  - 注意：這可能會停止其他 Python 背景程式。
    CHOICE /C YN /M "是否要強制結束所有 pythonw.exe 程序？(Y/N)"
    if errorlevel 2 goto SkipKill
    if errorlevel 1 (
        taskkill /F /IM pythonw.exe >nul 2>&1
        echo  - 已結束程序。
    )
) else (
    echo  - 目前沒有發現正在執行的服務。
)

:SkipKill
echo.
echo ==========================================
echo 清除作業完成！
echo.
echo 若要完全刪除此程式，請直接由檔案總管刪除整個資料夾：
echo %~dp0
echo ==========================================
pause
