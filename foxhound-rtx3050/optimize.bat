@echo off
setlocal
rem Optional: change this path for a nonstandard installation.
set "FOX_CONFIG=%LOCALAPPDATA%\foxhound\launcher.ini"
set "FOX_MODE=%~1"
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $p=$env:FOX_CONFIG; if (!(Test-Path -LiteralPath $p -PathType Leaf)) { throw 'Config not found. Run launcher once or edit FOX_CONFIG.' }; if (Get-Process Foxhound,victory -ErrorAction SilentlyContinue) { throw 'Close Foxhound and victory.exe first.' }; $bak=$p+'.rtx3050.bak'; if ($env:FOX_MODE -eq '/restore') { if (!(Test-Path -LiteralPath $bak)) { throw 'Backup not found.' }; Copy-Item -LiteralPath $bak -Destination $p -Force; Write-Host 'Restored'; exit 0 }; if ($env:FOX_MODE) { throw 'Unknown argument. Use /restore or no argument.' }; $lines=[IO.File]::ReadAllLines($p); $settings=[ordered]@{dlss='performance';fps='30';extra='THIN_THREADS=6 VICTORY_PRIORITY_TIERS=2,1,0'}; foreach ($k in $settings.Keys) { if (@($lines -match ('^'+$k+'=')).Count -ne 1) { throw ('Missing or duplicate key: '+$k) } }; if (!(Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $p -Destination $bak }; for ($i=0;$i -lt $lines.Length;$i++) { foreach ($k in $settings.Keys) { if ($lines[$i] -match ('^'+$k+'=')) { $lines[$i]=$k+'='+$settings[$k]; break } } }; [IO.File]::WriteAllLines($p,$lines,(New-Object System.Text.UTF8Encoding($false))); Write-Host ('Updated: '+$p); Write-Host ('Backup: '+$bak)"
if errorlevel 1 (
  echo Configuration update failed.
  pause
  exit /b 1
)
echo Done.
pause
exit /b 0
