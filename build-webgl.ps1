# Builds the compressed WebGL player into .\webgl using Unity 2020.3.26f1 (needs an activated Unity licence).
# private package cache: the shared one under %LOCALAPPDATA% can be locked by other Unity processes
$env:UPM_CACHE_ROOT = "$PSScriptRoot\Library\upm-cache"
$unity = "C:\Program Files\Unity\Hub\Editor\2020.3.26f1\Editor\Unity.exe"
# Unity.exe is a GUI-subsystem program, so PowerShell won't wait for it unless told to
$p = Start-Process $unity -Wait -PassThru -NoNewWindow -ArgumentList @(
    '-batchmode', '-quit', '-projectPath', "`"$PSScriptRoot`"",
    '-executeMethod', 'WebGLBuild.Build', '-logFile', "`"$PSScriptRoot\build.log`"")
if ($p.ExitCode -ne 0) { Write-Error "Build failed (exit $($p.ExitCode)), see build.log"; exit 1 }
Write-Host "Built to $PSScriptRoot\webgl"
