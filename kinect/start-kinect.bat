@echo off
title Wand Play - Kinect helper
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0kinect-bridge.ps1" %*
pause
