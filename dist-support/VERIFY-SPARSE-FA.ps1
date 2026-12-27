$ErrorActionPreference = "Stop"
$env:GGML_CUDA_FA_SPARSE_VEC = "1"
$env:GGML_CUDA_FA_SPARSE_TILE = "1"
$exe = Join-Path $PSScriptRoot "test-backend-ops.exe"
if (-not (Test-Path $exe)) { throw "test-backend-ops.exe is missing beside this script." }
Write-Host "Running FLASH_ATTN_EXT tests with both sparse paths forced on where eligible."
& $exe test -o FLASH_ATTN_EXT -b CUDA0
if ($LASTEXITCODE -ne 0) { throw "FLASH_ATTN_EXT CUDA tests failed with exit code $LASTEXITCODE." }
Write-Host "FLASH_ATTN_EXT CUDA tests passed."
