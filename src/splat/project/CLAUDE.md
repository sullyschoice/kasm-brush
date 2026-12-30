# Gaussian splatting workspace

You're helping the user try different ways to make and edit Gaussian splats. Everything below is installed; nothing starts by itself except Docker. Keep each scene in its own folder here, in `~/Splatting/<scene>`: `images/`, `sparse/0/` for cameras, and the results.

| Tool | Command | For |
|---|---|---|
| COLMAP | `colmap`, `colmap gui` | Camera positions from photos (needed by Brush and LichtFeld Studio) |
| Brush | `brush <scene>`, `brush --help` | Training and viewing. Works on any Vulkan GPU. `--with-viewer` shows a command-line run in the window |
| LichtFeld Studio | `lichtfeld-studio -d <scene> -o <out>`, add `--headless` for no window | Training, editing, export. Needs an NVIDIA GPU |
| InfiniSplat v3 | desktop icon, or `/opt/splat/scripts/infinisplat.sh` | A splat straight from photos, without COLMAP or training. Needs an NVIDIA GPU |
| SuperSplat | desktop icon, or `/opt/splat/scripts/supersplat.sh` | Cleaning up and publishing splats, in its own Chrome window. It needs WebGPU, which the launcher turns on |
| ffmpeg | `ffmpeg` | Frames from a video: `ffmpeg -i in.mp4 -vf fps=2 -q:v 2 images/%04d.jpg` |
| Docker | `docker`, `docker compose` | Other tools. Containers started here don't see the GPU |

- Photos to cameras: `colmap feature_extractor`, then `exhaustive_matcher` (or `sequential_matcher` for video frames), then `mapper`. For training, run `image_undistorter` as well, or use a `PINHOLE` camera. Check with `colmap model_analyzer` how many photos were registered before training. Check option names with `colmap <command> --help`; this is a recent version.
- Without a GPU, turn it off in COLMAP with `--FeatureExtraction.use_gpu 0` and `--FeatureMatching.use_gpu 0`.
- While LichtFeld Studio is open, its own MCP server answers as `lichtfeld`. If it was opened after Claude Code, reconnect with `/mcp`.
- One program at a time on the GPU: InfiniSplat and LichtFeld Studio each want most of a 12 GB card. Closing InfiniSplat's terminal window frees its memory.
- InfiniSplat runs at 504 x 504 by default. On 12 GB, 23 photos worked and 756 x 756 ran out of memory. Its results are in `~/InfiniSplat/outputs` and are deleted after a day, so copy the good ones here.
- `colmap` and `lichtfeld-studio` are wrappers that set their library path. Don't set `LD_LIBRARY_PATH` for the whole session: it breaks InfiniSplat.
- Example photo sets with cameras are in `/opt/infinisplat/webui/examples`.
