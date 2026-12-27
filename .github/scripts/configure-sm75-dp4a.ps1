param(
    [Parameter(Mandatory = $true)]
    [string]$SourceRoot
)

$ErrorActionPreference = "Stop"
$cmakePath = Join-Path $SourceRoot "ggml/src/ggml-cuda/CMakeLists.txt"
if (-not (Test-Path $cmakePath)) {
    throw "Cannot find upstream CUDA CMakeLists.txt: $cmakePath"
}

# Do not rewrite per-source CUDA architectures. CMake's global
# CMAKE_CUDA_ARCHITECTURES=75 must apply to every CUDA translation unit.
# In particular, MMQ must not be compiled as compute_61 PTX: its host-side
# __CUDA_ARCH_LIST__ would then report 610 and runtime dispatch could select
# a kernel variant whose Turing-only device code was compiled out.
Write-Host "SM75 architecture is controlled globally by CMAKE_CUDA_ARCHITECTURES=75; no per-source overrides applied."
