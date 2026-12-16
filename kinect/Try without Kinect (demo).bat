@echo off
title Wand Play - Kinect helper (DEMO)
rem Tries everything except the Kinect itself: a pretend Kinect, no Kinect or Kinect software needed.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0kinect-bridge.ps1" -Open -Demo %*
pause
