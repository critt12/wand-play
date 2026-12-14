@echo off
title Wand Play - Kinect helper (iPad over Wi-Fi)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0kinect-bridge.ps1" -Lan %*
pause
