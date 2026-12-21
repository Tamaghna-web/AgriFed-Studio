Set shell = CreateObject("WScript.Shell")
shell.CurrentDirectory = "D:\Projects\AgriFed"
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File ""D:\Projects\AgriFed\AgriFedApp.ps1"""
shell.Run cmd, 0, False
