Set objShell = CreateObject("WScript.Shell")
' 取得目前腳本目錄
strPath = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
' 使用 pythonw 執行 main.py (pythonw 不會跳出黑色視窗)
objShell.Run "pythonw.exe """ & strPath & "\main.py""", 0, False
