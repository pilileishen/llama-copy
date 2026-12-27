# llama-copy — Abject sparse Flash Attention / SM75 DP4A

Portable Windows x64 CUDA build targeting the GTX 1660 Ti Laptop (Turing SM75, 6 GB VRAM).

## Included optimizations

- The recovered Abject-Ruin-9448 sparse Flash Attention patch, applied without rewriting its diff.
- Upstream llama.cpp pinned to commit `7258196`, the exact base specified by the patch.
- Sparse Vec path (decode): enabled by default from 4096 cached cells.
- Sparse Tile path (prefill): enabled by default from 8192 cached cells.
- Sparse paths only activate when the attention mask is sufficiently sparse and the patch's shape/feature conditions are satisfied.
- **All CUDA translation units, including MMQ and Flash Attention, are compiled for SM75.** Turing supports DP4A, so the Pascal-only `compute_61` override is unnecessary and unsafe here.
- `GGML_CUDA_FORCE_MMQ=ON`.

## Build and verification

GitHub Actions builds on a Windows cloud runner with CUDA 12.8; no local CUDA Toolkit is required. The workflow compiles `llama-server` and `test-backend-ops`, checks the CUDA binary for SM75 PTX and native SM75 code, then packages the portable runtime.

The previous split-architecture build compiled MMQ translation units as `compute_61` while other CUDA units targeted SM75. That made MMQ's embedded architecture list report 610, allowing host-side dispatch and device-side template availability to disagree. The split has been removed: CMake's global `CMAKE_CUDA_ARCHITECTURES=75` now applies consistently to all CUDA translation units.

The GitHub-hosted runner has no GTX 1660 Ti GPU. Therefore it cannot execute or certify the CUDA kernels. The ZIP includes `VERIFY-SPARSE-FA.ps1`; run it on the target GTX 1660 Ti to execute the `FLASH_ATTN_EXT` backend tests with both sparse paths forced on where eligible. This is runtime verification, not a performance benchmark.

The patch's original test counts (58/58 sparse cases and 4477/4477 full suite) are claims from the recovered patch notes, not results from this cloud build.

## Sparse-path controls

- `GGML_CUDA_FA_SPARSE_VEC`: unset = default threshold 4096; `0` disables; positive integer overrides threshold.
- `GGML_CUDA_FA_SPARSE_TILE`: unset = default threshold 8192; `0` disables; positive integer overrides threshold.

The switches are read once at process startup. The sparse implementation is selective; ordinary dense attention continues to use the normal kernels.

## User machine constraints

- No local compilation.
- No local CUDA Toolkit installation.
- Does not modify CUDA 13 or PolyStrata.
- Portable ZIP only; keep the existing working engine intact.

## Important limitation

A successful cloud build and architecture inspection prove that the code compiled and the intended architecture images were embedded. They do not prove runtime correctness or speed on the physical GTX 1660 Ti. Those must be measured on the target machine.
