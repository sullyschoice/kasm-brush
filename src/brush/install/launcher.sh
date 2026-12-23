#!/usr/bin/env bash
# Brush renders through wgpu/Vulkan. If no hardware Vulkan device is usable (no GPU attached
# to the session), pin Mesa's software Vulkan (lavapipe) so wgpu doesn't trip over broken ICDs.
# vulkaninfo runs without a display: its X surface test fails under Xvnc even when the GPU works.
if ! env -u DISPLAY -u WAYLAND_DISPLAY vulkaninfo --summary 2>/dev/null \
        | grep -qE "PHYSICAL_DEVICE_TYPE_(DISCRETE|INTEGRATED|VIRTUAL)_GPU"; then
    LVP=$(ls /usr/share/vulkan/icd.d/lvp_icd*.json 2>/dev/null | head -1)
    [ -n "$LVP" ] && export VK_ICD_FILENAMES="$LVP"
fi
cd "$HOME"
exec /opt/brush/brush_app "$@"
