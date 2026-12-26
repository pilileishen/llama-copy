param(
    [Parameter(Mandatory = $true)]
    [string]$SourceRoot
)

$ErrorActionPreference = "Stop"
$cmakePath = Join-Path $SourceRoot "ggml/src/ggml-cuda/CMakeLists.txt"
if (-not (Test-Path $cmakePath)) {
    throw "Cannot find upstream CUDA CMakeLists.txt: $cmakePath"
}

$content = Get-Content -Raw -Path $cmakePath
$marker = "SM75_DP4A_SPLIT_ARCH_PATCH"
if ($content.Contains($marker)) {
    Write-Host "SM75 split-architecture patch already present."
    exit 0
}

$anchor = @'
    ggml_add_backend_library(ggml-cuda
                             ${GGML_HEADERS_CUDA}
                             ${GGML_SOURCES_CUDA}
                            )
'@

$patch = @'
    ggml_add_backend_library(ggml-cuda
                             ${GGML_HEADERS_CUDA}
                             ${GGML_SOURCES_CUDA}
                            )

    # SM75_DP4A_SPLIT_ARCH_PATCH
    # Keep the normal CUDA translation units native to Turing, including
    # fattn.cu and every FlashAttention template instance. Compile only the
    # MMQ host dispatcher and its template instances as Pascal PTX so their
    # host/device configuration selects the DP4A MMQ implementation on SM75.
    set_property(TARGET ggml-cuda PROPERTY CUDA_ARCHITECTURES OFF)
    foreach(_sm75_cuda_src IN LISTS GGML_SOURCES_CUDA)
        if(_sm75_cuda_src MATCHES "/mmq\\.cu$" OR
           _sm75_cuda_src MATCHES "/template-instances/mmq.*\\.cu$")
            set_source_files_properties("${_sm75_cuda_src}" PROPERTIES
                COMPILE_OPTIONS "--generate-code=arch=compute_61,code=compute_61")
            message(STATUS "SM75 DP4A: ${_sm75_cuda_src} -> compute_61 PTX")
        else()
            set_source_files_properties("${_sm75_cuda_src}" PROPERTIES
                COMPILE_OPTIONS "--generate-code=arch=compute_75,code=sm_75")
        endif()
    endforeach()
'@

if (-not $content.Contains($anchor)) {
    throw "Upstream CMake anchor changed; refusing to apply an unsafe patch."
}

$content = $content.Replace($anchor, $patch)
Set-Content -Path $cmakePath -Value $content -NoNewline
Write-Host "Applied SM75 split architecture: MMQ=compute_61 PTX; all other CUDA TUs=sm_75."
