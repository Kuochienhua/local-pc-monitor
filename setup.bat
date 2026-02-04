@echo off
chcp 65001 >nul
setlocal

echo ==========================================
echo       PC Monitor 自動安裝精靈
echo ==========================================
echo.

:: 1. 檢查 Python 是否存在
echo [1/2] 檢查 Python 環境...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo  - 錯誤：未偵測到 Python。
    echo.
    echo ----------------------------------------------------------------
    echo 您需要安裝 Python 才能執行此程式。
    echo 系統將嘗試使用 Windows Package Manager (winget) 自動安裝 Python 3。
    echo.
    echo *注意：安裝過程中可能會跳出確認視窗，請點選「是」。
    echo *注意：安裝完成後，您可能需要【重新啟動電腦】或【重開此檔案】。
    echo ----------------------------------------------------------------
    echo.
    CHOICE /C YN /M "是否嘗試自動安裝 Python? (Y=是, N=否/我會手動安裝)"
    
    if errorlevel 2 (
        echo.
        echo 請前往 https://www.python.org/downloads/ 下載並安裝 Python。
        echo 安裝時請務必勾選 "Add Python to PATH"。
        pause
        exit /b
    )

    echo.
    echo 正在執行: winget install -e --id Python.Python.3
    winget install -e --id Python.Python.3.12 --source winget
    
    if %errorlevel% neq 0 (
        echo.
        echo 自動安裝失敗。可能是您的系統不支援 winget 或網路問題。
        echo 請前往 https://www.python.org/downloads/ 手動安裝。
        pause
        exit /b
    )

    echo.
    echo ========================================================
    echo Python 安裝似乎已完成！
    echo 請 **關閉此視窗**，然後 **重新執行 setup.bat** 以繼續安裝套件。
    echo (如果您直接繼續，可能會因為環境變數未更新而失敗)
    echo ========================================================
    pause
    exit /b
) else (
    for /f "tokens=*" %%i in ('python --version') do echo  - 已安裝: %%i
)

:: 2. 安裝依賴套件
echo.
echo [2/2] 安裝/更新 必要套件...
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

if %errorlevel% neq 0 (
    echo.
    echo 套件安裝發生錯誤！請檢查網路連線或錯誤訊息。
    pause
    exit /b
)

echo.
echo ==========================================
echo 安裝成功！環境已準備就緒。
echo ==========================================
echo.
echo [可用指令]
echo 1. 執行 main.py            - 測試執行 (會有黑視窗)
echo 2. 執行 run_background.bat - 背景執行 (無黑視窗，推薦)
echo 3. 執行 add_to_startup.bat - 設定開機自動背景執行
echo.
pause
