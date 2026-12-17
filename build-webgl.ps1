# Builds the compressed WebGL player into .\webgl using Unity 2020.3.26f1 (needs an activated Unity licence).
$unity = "C:\Program Files\Unity\Hub\Editor\2020.3.26f1\Editor\Unity.exe"
& $unity -batchmode -quit -projectPath $PSScriptRoot -executeMethod WebGLBuild.Build -logFile "$PSScriptRoot\build.log"
if ($LASTEXITCODE -ne 0) { Write-Error "Build failed, see build.log"; exit 1 }
Write-Host "Built to $PSScriptRoot\webgl"
