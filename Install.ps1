param([switch]$NoLaunch)
$ErrorActionPreference='Stop'
$dir=Join-Path $env:LOCALAPPDATA 'Programs\AdaptiveBrightnessSync'
New-Item -ItemType Directory -Force $dir | Out-Null
$target=Join-Path $dir 'Brightness.ps1'
Copy-Item -LiteralPath "$PSScriptRoot\Brightness.ps1" -Destination $target -Force
$path=Join-Path ([Environment]::GetFolderPath('Programs')) 'Adaptive Brightness Sync.lnk'
$s=(New-Object -ComObject WScript.Shell).CreateShortcut($path)
$s.TargetPath="$PSHOME\powershell.exe"
$s.Arguments='-STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "'+$target+'"'
$s.WorkingDirectory=$dir
$s.Save()
if(!$NoLaunch){Start-Process -FilePath $path}
