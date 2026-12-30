#!/usr/bin/env bash
# InfiniSplat's web page on http://localhost:7860
cd /opt/infinisplat/webui || exit 1
echo "Starting InfiniSplat. The browser opens when it's ready. Close this window to stop it."
# Kasm's library path has a cuDNN that doesn't match the one PyTorch brings
unset LD_LIBRARY_PATH
export GRADIO_SSR_MODE=false GRADIO_ANALYTICS_ENABLED=False HF_HUB_DISABLE_TELEMETRY=1
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
# With less than 22 GB, keep only the active model on the GPU
if [ -z "$SPLATANYTHING_OFFLOAD" ]; then
    MEMORY=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -1)
    SPLATANYTHING_OFFLOAD=1
    [ "${MEMORY:-0}" -ge 22000 ] 2>/dev/null && SPLATANYTHING_OFFLOAD=0
fi
export SPLATANYTHING_OFFLOAD
mkdir -p "$HOME/InfiniSplat/outputs"
/opt/infinisplat/venv/bin/python app.py --host 127.0.0.1 --port "${INFINISPLAT_PORT:-7860}" \
    --ckpt_path "$INFINISPLAT_WEIGHTS/SplatAnything.ckpt" \
    --geometry_ckpt_path "$INFINISPLAT_WEIGHTS/worldmirror2.safetensors" \
    --sky_onnx_path "$INFINISPLAT_WEIGHTS/skyseg.onnx" \
    --output_dir "$HOME/InfiniSplat/outputs" "$@"
echo
read -rp "InfiniSplat stopped. Press Enter to close. "
