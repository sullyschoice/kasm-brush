# Gaussian splatting tools for Kasm Workspaces

A Kasm workspace with the tools to make, train and edit Gaussian splats in one desktop, for trying out different workflows. It's based on Kasm's Docker-in-Docker desktop.

## What's included

| Tool | Use it for |
|---|---|
| [Brush](https://github.com/ArthurBrussee/brush) | Training and viewing splats on any modern GPU |
| [LichtFeld Studio](https://github.com/MrNeRF/LichtFeld-Studio) | Training, editing and exporting splats (NVIDIA) |
| [COLMAP](https://colmap.github.io/) | Finding camera positions from photos, with CUDA |
| [InfiniSplat v3](https://github.com/zju3dv/InfiniSplat) | A splat straight from photos, video or a panorama, without training (NVIDIA) |
| [SuperSplat](https://github.com/playcanvas/supersplat) | Cleaning up, editing and publishing splats, running locally in the browser |
| [Claude Code](https://claude.com/product/claude-code) | Running the tools for you. Sign in with your own account |
| Docker, Docker Compose, Google Chrome, VS Code, nomacs, ffmpeg | |

Docker starts by itself. Everything else opens from its desktop icon.

## Kasm settings

Docker needs a privileged container, so put this in the workspace's **Docker Run Config Override**. The registry entry has it already.

```json
{"hostname": "kasm", "privileged": true}
```

A privileged session can take control of the server it runs on. Only give this workspace to people you trust.

Give it an NVIDIA GPU, 4 or more CPU cores and 16 GB of memory. A persistent profile keeps your scenes and InfiniSplat's model files.

## InfiniSplat

The first start downloads its model files (16.5 GB) to `~/InfiniSplat/checkpoints`. This image has the changes to run it on a GPU with 12 GB: only the active model stays on the GPU, and pictures start at 504 × 504. With 22 GB or more, both models stay on the GPU. Results older than a day are deleted from `~/InfiniSplat/outputs`.

| Variable | Default | Purpose |
|---|---|---|
| `INFINISPLAT_WEIGHTS` | `~/InfiniSplat/checkpoints` | Folder with the model files, such as one shared between sessions |
| `SPLATANYTHING_OFFLOAD` | by GPU memory | `1` keeps only the active model on the GPU, `0` keeps both |

It's free for personal use, research and evaluation. [A company or other organization has to register first](https://github.com/zju3dv/InfiniSplat/blob/main/LICENSE), also free.

## Image tags

| Tag | Kasm version |
|---|---|
| `1.20.0-rolling` | 1.20 and newer |
| `1.19.0-rolling`, `latest` | 1.19 and older |

## Build

```bash
sudo docker build -t splatting .
# Kasm 1.20
sudo docker build --build-arg BASE_TAG=develop -t splatting:1.20 .
```

COLMAP and LichtFeld Studio are copied from their own Sully's Choice images instead of being compiled again, so new versions arrive after those images are rebuilt. Images are rebuilt monthly. This is an unofficial image, not made or supported by the authors of these tools.
