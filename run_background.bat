@echo off
chcp 65001 >nul
start "" pythonw main.py
echo 服務已在背景啟動。
echo 您可以關閉此視窗，服務將繼續執行。
echo 若要停止服務，請在工作管理員結束 "pythonw.exe" 程序。
pause
