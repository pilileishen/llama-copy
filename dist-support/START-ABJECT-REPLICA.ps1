$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$exe = Join-Path $root "llama-server.exe"
$model = "F:\models\PolyStrata-data\models\qwen4-gsq-swift-heretic-iq2_S\Swift-Qwen4-35B-A3B-Uncensored-Heretic-GSQ-RCO-IQ2_S-00001-of-00002.gguf"
$public = Join-Path $root "public"

if (-not (Test-Path $exe)) { throw "llama-server.exe is missing from this folder." }
if (-not (Test-Path $model)) { throw "The configured IQ2_S model shard was not found: $model" }
if (-not (Test-Path (Join-Path $root "cudart64_12.dll"))) { throw "CUDA 12 runtime DLLs are missing from this folder." }
$listener = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if ($listener) {
    $pids = ($listener | Select-Object -ExpandProperty OwningProcess -Unique) -join ", "
    throw "Port 8080 is already in use (PID: $pids). Close the other model server first. This script will not kill it."
}
if (-not (Test-Path $public)) { New-Item -ItemType Directory -Force -Path $public | Out-Null }

$env:GGML_CUDA_ENABLE_UNIFIED_MEMORY = "1"
$env:GGML_CUDA_FA_SPARSE_VEC = "4096"
$env:GGML_CUDA_FA_SPARSE_TILE = "8192"

Write-Host "Starting Qwen4 IQ2_S with Abject sparse Flash Attention on 127.0.0.1:8080"
Write-Host "Sparse Vec threshold: 4096 cached cells; Sparse Tile threshold: 8192 cached cells"
Write-Host "Stop the server with Ctrl+C. Existing port-8080 processes are never terminated by this script."
$log = Join-Path $public "server.log"

& $exe `
  -m $model `
  -ngl 99 `
  --fit off `
  -np 1 `
  --jinja `
  -c 131072 `
  --cache-type-k q4_0 `
  --cache-type-v q4_0 `
  --flash-attn on `
  --n-cpu-moe 40 `
  --moe-cache-mib 1504 `
  --moe-cache-cpu-share 0.8 `
  --load-mode none `
  --lazy-mode on `
  -b 4096 `
  -ub 4096 `
  -t 6 `
  -tb 8 `
  --metrics `
  --path $public `
  --host 127.0.0.1 `
  --port 8080 *> $log
exit $LASTEXITCODE
