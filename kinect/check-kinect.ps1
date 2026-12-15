# Wand Play - Kinect setup check for Windows 10/11. Only looks, changes nothing.
# Run it with check-kinect.bat. It checks each piece in order and says in plain words what to do about anything wrong.

$ErrorActionPreference = 'Continue'
$Host.UI.RawUI.WindowTitle = 'Wand Play - Kinect setup check'
$bad = 0
function Ok($t)   { Write-Host "  [OK]   $t" -ForegroundColor Green }
function Warn($t) { Write-Host "  [!]    $t" -ForegroundColor Yellow }
function Bad($t)  { Write-Host "  [X]    $t" -ForegroundColor Red; $script:bad++ }
function Tip($t)  { Write-Host "         $t" }

Write-Host ''
Write-Host 'WAND PLAY - KINECT SETUP CHECK' -ForegroundColor Cyan
Write-Host ''

# 1. Windows
$os = Get-CimInstance Win32_OperatingSystem
Write-Host "1. Windows: $($os.Caption) (build $($os.BuildNumber))"
if ([int]$os.BuildNumber -ge 22000) { Warn 'Windows 11: the Kinect drivers are from 2013, made for Windows 7/8. They usually work; if not, step 4 below says what to try.' }
else { Ok 'Windows version is fine.' }
Write-Host ''

# 2. Kinect SDK
$dll = Join-Path ${env:ProgramFiles} 'Microsoft SDKs\Kinect\v1.8\Assemblies\Microsoft.Kinect.dll'
Write-Host '2. Kinect for Windows SDK v1.8'
if (Test-Path $dll) { Ok 'Installed.' }
else {
  Bad 'Not installed.'
  Tip 'Unplug the Kinect. Download "Kinect for Windows SDK v1.8" (KinectSDK-v1.8-Setup.exe) from:'
  Tip '  https://www.microsoft.com/en-us/download/details.aspx?id=40278'
  Tip 'Run it, restart the PC, then plug the Kinect in (power brick in the wall first, then USB).'
}
Write-Host ''

# 3. Memory integrity (Windows security) can stop the old Kinect driver from loading
Write-Host '3. Windows "Memory integrity" (Core isolation)'
$hv = $null
try { $hv = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -ErrorAction Stop).Enabled } catch {}
if ($hv -eq 1) {
  Warn 'On. This can stop the 2013 Kinect camera driver from loading (the Kinect then shows only as audio, or with an error).'
  Tip 'Only if step 4 shows a problem: Start > Windows Security > Device security > Core isolation details >'
  Tip 'Memory integrity: Off, then restart. (It is a security feature: turn it back on if you stop using the Kinect.)'
} else { Ok 'Off (nothing in the way of the Kinect driver).' }
Write-Host ''

# 4. The Kinect itself, as Windows sees it
Write-Host '4. The Kinect in Device Manager'
$devs = @()
try { $devs = Get-PnpDevice -PresentOnly -ErrorAction Stop | Where-Object { $_.FriendlyName -match 'Kinect' -or $_.FriendlyName -match 'Xbox NUI' } } catch {}
if (-not $devs -or $devs.Count -eq 0) {
  Bad 'Windows does not see a Kinect.'
  Tip 'Check: the adapter''s power brick is in the wall (the Kinect''s green light blinks when it has power),'
  Tip 'the USB plug is in a port on the BACK of the PC (not a hub, not the front panel), and the SDK is installed (step 2).'
  Tip 'Try another USB port. A USB 2.0 port (black inside) is the most reliable for this 2010 sensor.'
} else {
  foreach ($d in $devs) {
    if ($d.Status -eq 'OK') { Ok "$($d.FriendlyName)" }
    else {
      $code = ''
      try { $code = (Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName 'DEVPKEY_Device_ProblemCode' -ErrorAction Stop).Data } catch {}
      Bad "$($d.FriendlyName): $($d.Status) (problem code $code)"
    }
  }
  $cam = $devs | Where-Object { $_.FriendlyName -match 'Camera' }
  if (-not $cam) {
    Bad 'The Kinect''s camera part is missing (only audio or other parts show up).'
    Tip 'This is the usual Windows 11 problem. Try in this order, testing after each:'
    Tip '  a) Unplug the Kinect''s USB and power for 10 seconds, plug power in first, then USB, in a back USB port.'
    Tip '  b) Turn off Memory integrity (step 3) and restart.'
    Tip '  c) Device Manager > View > Show hidden devices: uninstall every Kinect entry (tick "delete the driver"),'
    Tip '     uninstall the SDK, restart, install the SDK again, restart, plug the Kinect in.'
  } elseif (($cam | Where-Object { $_.Status -ne 'OK' })) {
    Tip 'The camera driver is there but not working: try a) b) c) from the list above (unplug and replug first).'
  }
}
Write-Host ''

# 5. Ask the Kinect itself (needs the SDK)
Write-Host '5. Talking to the Kinect'
if (Test-Path $dll) {
  try {
    Add-Type -Path $dll
    $all = [Microsoft.Kinect.KinectSensor]::KinectSensors
    if ($all.Count -eq 0) { Bad 'The Kinect software finds no sensor (see step 4).' }
    foreach ($k in $all) {
      switch ($k.Status.ToString()) {
        'Connected' { Ok 'The Kinect answers and is ready.' }
        'NotPowered' { Bad 'Kinect has no power: plug the power brick of the adapter into the wall.' }
        'InsufficientBandwidth' { Bad 'The USB port is too busy: use a back USB port with nothing else on the same port group (webcams, drives). Not through a hub.' }
        'Initializing' { Warn 'Still starting: wait 10 seconds and run this check again.' }
        'NotReady' { Bad 'Driver not ready: unplug the USB for 10 seconds and plug it back in.' }
        default { Bad "Kinect status: $($k.Status). Unplug USB and power for 10 seconds, then try again." }
      }
    }
  } catch { Bad "Could not load the Kinect software: $($_.Exception.Message)" }
} else { Warn 'Skipped: install the SDK first (step 2).' }
Write-Host ''

# 6. Port for the game
Write-Host '6. Port 8080 for the game'
$busy = $null
try { $busy = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction Stop } catch {}
if ($busy) { Warn 'Something is already using port 8080 (maybe the helper is already running: that is fine). If the helper says it cannot start, start it with: start-kinect.bat -Port 8090' }
else { Ok 'Free.' }
Write-Host ''

# 7. Browser
Write-Host '7. Browser'
$br = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "${env:ProgramFiles}\Microsoft\Edge\Application\msedge.exe",
        "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe", "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ }
if ($br) { Ok "Found $(Split-Path ($br | Select-Object -First 1) -Leaf)." } else { Warn 'No Edge or Chrome found: install one of them for full-screen play.' }
Write-Host ''

if ($bad -eq 0) { Write-Host 'All good. Start "Play Wand Play.bat".' -ForegroundColor Green }
else { Write-Host "$bad thing(s) to fix above. Fix the first one, then run this check again." -ForegroundColor Yellow }
Write-Host ''
