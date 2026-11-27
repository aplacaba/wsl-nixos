@echo off

@rem launch emacs (path is relative to this .bat, not the current directory)
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0launch-emacs.ps1"
