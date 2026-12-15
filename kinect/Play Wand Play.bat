@echo off
title Wand Play - Kinect helper
rem Starts the Kinect helper and opens the game full screen on this PC (Alt+F4 closes the game).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0kinect-bridge.ps1" -Open %*
pause
