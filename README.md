# llama-copy

Windows x64 CUDA build of llama.cpp tailored for NVIDIA Turing SM75 GPUs without Tensor Cores (GTX 16-series).

## Goal

Produce a portable Windows build for the GTX 1660 Ti Laptop (SM75, 6 GB VRAM) with:

- CUDA 12.4 toolchain used only on GitHub Actions runners.
- DP4A/Pascal MMQ code compiled as compute_61 PTX for execution on SM75.
- All non-MMQ CUDA translation units compiled as native sm_75 code, retaining Turing-specific Flash Attention compilation.
- Upstream Qwen4 sparse-attention implementation, without copying third-party patches.
- A ZIP containing llama-server, required application DLLs, CUDA runtime DLLs, license, and build metadata.

## Architecture split

The workflow pins upstream llama.cpp commit `9835ebd03ce75497e8c6ab04397d1ef4a5c47ebe`.

The build patch changes only the CUDA target's architecture emission:

- `mmq.cu` and `template-instances/mmq*.cu`: `compute_61` PTX only. This makes the MMQ host/device configuration select the Pascal DP4A implementation; the NVIDIA driver JIT-compiles the PTX for the SM75 GPU.
- Every other CUDA translation unit: `sm_75` native code. This includes `mmvq.cu`, `fattn.cu`, and the FlashAttention template instances, preserving their Turing paths.
- `GGML_CUDA_FORCE_MMQ=ON` requests MMQ rather than allowing cuBLAS to take over the matrix multiplication path.

This is deliberately not a global `61-virtual;75-real` architecture list. A global list would compile the MMQ translation units for SM75 as well, allowing the driver to select their SM75 image instead of the Pascal PTX.

## Build and validation

GitHub Actions performs the build on Windows Server 2022 using CUDA 12.4. It checks the resulting CUDA backend DLL with `cuobjdump` and requires both:

- `compute_61` PTX (DP4A MMQ translation units)
- `sm_75` native code (Turing CUDA kernels / Flash Attention)

The runner has no matching physical GPU, so this validates compilation and embedded code targets only. Actual kernel correctness, runtime stability, and speed must still be tested on the GTX 1660 Ti.

## User machine constraints

- No local compilation.
- No local CUDA Toolkit installation.
- Do not modify the user's CUDA 13 or PolyStrata environment.
- Do not replace the current working engine.
- The user downloads only the final ZIP artifact.

## Status

- Repository initialized.
- Upstream source audited and pinned.
- Split-architecture build workflow added; first cloud build pending.
