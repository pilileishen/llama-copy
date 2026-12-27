param(
    [Parameter(Mandatory = $true)]
    [string]$SourceRoot,
    [string]$PatchPath = "./patches/sparse-fa-no-tensor-cores.patch"
)

$ErrorActionPreference = "Stop"
$patchFile = (Resolve-Path $PatchPath).Path
$patchText = Get-Content -Raw -Path $patchFile
$match = [regex]::Match($patchText, '(?m)^diff --git ')
if (-not $match.Success) {
    throw "Recovered patch does not contain a git diff."
}

# The first five lines are the author's patch notes; git apply receives only the diff.
$diffText = $patchText.Substring($match.Index)
if (-not $diffText.EndsWith("`n")) { $diffText += "`n" }
$tempPatch = Join-Path $env:RUNNER_TEMP "sparse-fa-no-tensor-cores.patch"
[System.IO.File]::WriteAllText($tempPatch, $diffText, [System.Text.UTF8Encoding]::new($false))

Push-Location $SourceRoot
try {
    git -c core.autocrlf=false apply --ignore-space-change --check $tempPatch
    if ($LASTEXITCODE -ne 0) {
        throw "Abject sparse Flash Attention patch does not apply cleanly to the pinned upstream source."
    }
    git -c core.autocrlf=false apply --ignore-space-change $tempPatch
    if ($LASTEXITCODE -ne 0) {
        throw "git apply failed for the Abject sparse Flash Attention patch."
    }
    Write-Host "Applied the recovered Abject-Ruin sparse Flash Attention patch without modifying its diff."
}
finally {
    Pop-Location
}
