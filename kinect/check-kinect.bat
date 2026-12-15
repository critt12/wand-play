@echo off
title Wand Play - Kinect setup check
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check-kinect.ps1"
pause
