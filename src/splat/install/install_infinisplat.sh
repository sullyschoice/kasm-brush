#!/usr/bin/env bash
# InfiniSplat v3 (SplatAnything): the code, its web page and Python environment, set up for GPUs from 12 GB.
# The model files (16.5 GB) are downloaded when a user opens it for the first time.
set -ex
HERE=$(cd "$(dirname "$0")" && pwd)
CODE_REV=8e8c2f33b7b2e01a77d47e73a8900bb9c86a9488       # github.com/zju3dv/InfiniSplat
WEBUI_REV=bcb83eb8e25b3fafbe52ca319b5c6a050796610a      # huggingface.co/spaces/ritianyu/SplatAnything
APP=/opt/infinisplat
WORK=$(mktemp -d)

git clone -q --filter=blob:none --no-checkout https://github.com/zju3dv/InfiniSplat.git "$WORK/code"
git -C "$WORK/code" sparse-checkout set --no-cone /LICENSE /InfiniSplat_v3
git -C "$WORK/code" checkout -q "$CODE_REV"
mkdir -p $APP
mv "$WORK/code/InfiniSplat_v3" "$WORK/code/LICENSE" $APP/
rm -rf $APP/InfiniSplat_v3/assets

git clone -q https://huggingface.co/spaces/ritianyu/SplatAnything $APP/webui
git -C $APP/webui checkout -q $WEBUI_REV
# Keeps only the active model on the GPU and starts at 504 x 504
git -C $APP/webui apply "$HERE/small-gpu.patch"
sed -i 's/0, 896, 896, False, gr.update/0, 504, 504, False, gr.update/' $APP/webui/demo/ui.py
[ "$(grep -c '896, 896' $APP/webui/demo/ui.py)" = 0 ]
rm -rf $APP/webui/.git

# The page expects examples/<category>/<number>
for category in object indoor street aerial rig pano; do
    mkdir -p $APP/webui/examples/$category
    mv $APP/InfiniSplat_v3/examples/$category $APP/webui/examples/$category/01
    ln -s ../../webui/examples/$category/01 $APP/InfiniSplat_v3/examples/$category
done

uv venv --python /usr/bin/python3 $APP/venv
uv pip install --no-cache --python $APP/venv/bin/python -r "$HERE/requirements.txt"

# The 3D viewer
cd $APP/webui
npm ci --ignore-scripts --no-audit --no-fund
node scripts/prepare_viewer_assets.cjs .cache/viewer-1.26.3

# The page writes previews here
chown -R 1000:1000 $APP/webui/.cache
rm -rf "$WORK" "$HOME/.npm" "$HOME/.cache/uv" /tmp/node-compile-cache
