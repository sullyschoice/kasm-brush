#!/usr/bin/env bash
# Puts COLMAP and the CUDA 12 libraries it uses in /out. LichtFeld Studio uses the same CUDA libraries.
set -ex
mkdir -p /out/opt/colmap/{bin,lib} /out/opt/cuda12/lib
cp /usr/local/bin/colmap /out/opt/colmap/bin/
cp -P /usr/local/lib/libonnxruntime*.so* /out/opt/colmap/lib/

# Kept out of the system folders, where PyTorch would mix them with its own
for lib in cudart.so.12 cublas.so.12 cublasLt.so.12 cufft.so.11 curand.so.10 nvjpeg.so.12; do
    cp -L "/usr/local/cuda/lib64/lib$lib" /out/opt/cuda12/lib/
done
for lib in /usr/lib/x86_64-linux-gnu/libcudnn*.so.9; do
    cp -L "$lib" /out/opt/cuda12/lib/
done
cp /usr/local/cuda/EULA.txt /out/opt/cuda12/ || true
du -sh /out/opt/*
