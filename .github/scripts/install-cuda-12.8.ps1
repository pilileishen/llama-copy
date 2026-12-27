$ErrorActionPreference = "Stop"
$version = "12.8"
$root = "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.8"
$download = Join-Path $env:RUNNER_TEMP "cuda-12.8-redist"
$extract = Join-Path $download "extract"
New-Item -ItemType Directory -Force -Path $root,$download,$extract | Out-Null

$packages = @(
    "cuda_cudart/windows-x86_64/cuda_cudart-windows-x86_64-12.8.90-archive.zip",
    "cuda_nvcc/windows-x86_64/cuda_nvcc-windows-x86_64-12.8.93-archive.zip",
    "cuda_nvrtc/windows-x86_64/cuda_nvrtc-windows-x86_64-12.8.93-archive.zip",
    "libcublas/windows-x86_64/libcublas-windows-x86_64-12.8.4.1-archive.zip",
    "cuda_nvtx/windows-x86_64/cuda_nvtx-windows-x86_64-12.8.90-archive.zip",
    "cuda_profiler_api/windows-x86_64/cuda_profiler_api-windows-x86_64-12.8.90-archive.zip",
    "visual_studio_integration/windows-x86_64/visual_studio_integration-windows-x86_64-12.8.90-archive.zip",
    "cuda_nvprof/windows-x86_64/cuda_nvprof-windows-x86_64-12.8.90-archive.zip",
    "cuda_cccl/windows-x86_64/cuda_cccl-windows-x86_64-12.8.90-archive.zip",
    "cuda_nvml_dev/windows-x86_64/cuda_nvml_dev-windows-x86_64-12.8.90-archive.zip",
    "libnvjitlink/windows-x86_64/libnvjitlink-windows-x86_64-12.8.93-archive.zip"
)

foreach ($relative in $packages) {
    $name = Split-Path $relative -Leaf
    $archive = Join-Path $download $name
    $url = "https://developer.download.nvidia.com/compute/cuda/redist/$relative"
    Write-Host "Downloading $name"
    curl.exe -L --fail --retry 3 $url -o $archive
    if ($LASTEXITCODE -ne 0) { throw "Download failed: $url" }

    $destination = Join-Path $extract ([IO.Path]::GetFileNameWithoutExtension($name))
    New-Item -ItemType Directory -Force -Path $destination | Out-Null
    Expand-Archive -Path $archive -DestinationPath $destination -Force
    $packageRoot = Get-ChildItem $destination -Directory | Select-Object -First 1
    if (-not $packageRoot) { throw "Archive layout unexpected: $name" }
    Copy-Item (Join-Path $packageRoot.FullName "*") $root -Recurse -Force
}

if (-not (Test-Path (Join-Path $root "bin/nvcc.exe"))) { throw "CUDA 12.8 nvcc.exe missing" }
"CUDA_PATH=$root" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
"CUDA_PATH_V12_8=$root" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
(Join-Path $root "bin") | Out-File -FilePath $env:GITHUB_PATH -Append -Encoding utf8
Write-Host "CUDA 12.8 redist toolchain installed on the GitHub runner."
