# Kasm Brush
Brush (https://github.com/ArthurBrussee/brush) is a 3D reconstruction engine using Gaussian splatting. It trains and views splats from COLMAP/Nerfstudio datasets and renders through WebGPU-compatible tech (wgpu/Vulkan). Packaged for Kasm Workspaces (https://kasmweb.com)

Load this image into Kasm Workspaces by adding the Sully's Choice Kasm Workspace Registry: https://sullyschoice.github.io/kasm-registry/

A GPU is strongly recommended. Without one Brush falls back to Mesa's software Vulkan renderer, which works for viewing but is far too slow for training.

## Tags
- `latest`, `1.19.0-rolling` - Kasm Workspaces 1.19 and older
- `1.20.0-rolling` - Kasm Workspaces 1.20 and newer

## Manual Run

```bash
sudo docker run --rm -it --shm-size=512m -p 6901:6901 -e VNC_PW=password --gpus all sccr.sullyschoice.net/sullyschoice/kasm-brush:latest
```

Access via your browser: `https://<your ip>:6901` username: `kasm` , password: `password`

## Build
```bash
sudo docker build -t brush:latest -f Dockerfile .
# Kasm 1.20 variant
sudo docker build --build-arg BASE_TAG=develop -t brush:1.20.0-rolling -f Dockerfile .
# Pin a Brush release instead of the latest
sudo docker build --build-arg BRUSH_VERSION=v0.3.0 -t brush:latest -f Dockerfile .
```
