#!/usr/bin/env bash
# SuperSplat runs in the browser, from a small web server that only this session can reach.
URL=http://localhost:3000/
if ! curl -fso /dev/null $URL; then
    setsid python3 -m http.server 3000 --bind 127.0.0.1 --directory /opt/supersplat >/tmp/supersplat.log 2>&1 &
    for _ in $(seq 20); do curl -fso /dev/null $URL && break; sleep 0.5; done
fi
# SuperSplat needs WebGPU, which Chrome on Linux doesn't always turn on.
FLAGS=(--enable-unsafe-webgpu)
# On an NVIDIA GPU it also needs Chrome's Vulkan mode, or it stops with "createBuffer failed". Without a GPU,
# that mode leaves the 3D view blank.
if nvidia-smi -L 2>/dev/null | grep -q '^GPU'; then
    FLAGS+=(--enable-features=Vulkan)
fi
# Chrome ignores flags if it's already open, so SuperSplat has its own profile.
exec google-chrome --user-data-dir="$HOME/.config/supersplat-chrome" "${FLAGS[@]}" --new-window $URL
