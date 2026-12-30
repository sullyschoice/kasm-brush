#!/usr/bin/env bash
# SuperSplat runs in the browser, from a small web server that only this session can reach.
URL=http://localhost:3000/
if ! curl -fso /dev/null $URL; then
    setsid python3 -m http.server 3000 --bind 127.0.0.1 --directory /opt/supersplat >/tmp/supersplat.log 2>&1 &
    for _ in $(seq 20); do curl -fso /dev/null $URL && break; sleep 0.5; done
fi
# SuperSplat needs WebGPU, which Chrome on Linux doesn't always turn on. Chrome ignores the flag if it's
# already open, so SuperSplat has its own profile.
exec google-chrome --user-data-dir="$HOME/.config/supersplat-chrome" --enable-unsafe-webgpu --new-window $URL
