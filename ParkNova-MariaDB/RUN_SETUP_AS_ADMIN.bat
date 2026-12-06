@echo off
REM Double-click this file. It opens PowerShell as Administrator and runs setup_parknova.ps1
REM (bypassing the "running scripts is disabled" policy for this one run only).
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%~dp0setup_parknova.ps1\"'"
