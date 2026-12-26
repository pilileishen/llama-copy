# llama-copy

Windows x64 CUDA build of llama.cpp tailored for NVIDIA Turing SM75 GPUs without Tensor Cores (GTX 16-series).

## Goal

Produce a portable Windows build for the user's GTX 1660 Ti Laptop (SM75, 6 GB VRAM) with:

- CUDA 12 runtime/toolchain in GitHub Actions only; no local compilation.
- DP4A/Pascal MMQ path for quantized matrix multiplication.
- Turing SM75-compatible Flash Attention kernels retained where technically possible.
- Upstream Qwen4 sparse-attention support.
- A ZIP artifact containing the executable and required runtime DLLs only.

## Non-goals

- Do not modify the user's existing CUDA 13 installation or PolyStrata setup.
- Do not require the user to download source code, compilers, SDKs, or build tools.
- Do not claim a build is optimized until the produced binary's compiled CUDA architectures and relevant kernel paths have been inspected.
- Do not replace the user's current working engine.

## Build strategy

1. Pin an upstream llama.cpp commit and record it in the build metadata.
2. Audit the current CUDA translation-unit layout before changing architecture flags.
3. Compile MMQ/MMVQ with the Pascal virtual architecture needed for DP4A on SM75.
4. Preserve the SM75 Flash Attention compilation path independently; do not apply a global SM61-only downgrade.
5. Review the known MMVQ architecture-selection workaround reported for 1660 Ti systems and determine whether it applies to the pinned upstream revision before patching.
6. Build on GitHub Actions and package a self-contained Windows ZIP.
7. Inspect build logs, architecture metadata, and binary contents before publishing an artifact.

## User hardware

- GPU: NVIDIA GeForce GTX 1660 Ti Laptop, 6 GB, compute capability 7.5 (SM75), no Tensor Cores.
- CPU: Intel Core i7-9750H.
- OS: Windows 11 x64.
- Existing CUDA 13 / PolyStrata installation must remain untouched.

## Status

Repository initialized. The actual build workflow will be added after the CUDA source audit, so the first published binary does not silently lose the SM75 Flash Attention path or ship an unverified architecture mix.
