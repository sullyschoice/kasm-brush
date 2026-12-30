#!/usr/bin/env bash
# Commands, desktop icons and a check that every program finds its libraries.
set -ex
chmod +x /opt/splat/scripts/*.sh
ln -s /opt/splat/scripts/colmap.sh /usr/local/bin/colmap
ln -s /opt/splat/scripts/lichtfeld.sh /usr/local/bin/lichtfeld-studio

shortcut() { # id name comment command icon
    cat > "/usr/share/applications/$1.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=$2
Comment=$3
Exec=$4
Icon=/opt/splat/icons/$5
Terminal=false
Categories=Graphics;3DGraphics;
DESKTOP
    cp "/usr/share/applications/$1.desktop" "$HOME/Desktop/"
    chmod +x "$HOME/Desktop/$1.desktop"
}
shortcut brush "Brush" "Train and view Gaussian splats" /opt/brush/launcher.sh brush.png
shortcut lichtfeld "LichtFeld Studio" "Train, edit and export Gaussian splats" "/opt/splat/scripts/lichtfeld_desktop.sh" lichtfeld.png
shortcut colmap "COLMAP" "Find camera positions from photos" "/opt/splat/scripts/colmap.sh gui" colmap.png
shortcut supersplat "SuperSplat" "Clean up, edit and publish splats" /opt/splat/scripts/supersplat.sh supersplat.png
shortcut infinisplat "InfiniSplat v3" "Make a splat from photos in about a minute" /opt/splat/scripts/infinisplat.sh infinisplat.svg
shortcut claude-code "Claude Code" "Ask Claude to run the splatting tools" /opt/splat/scripts/claude_terminal.sh x
sed -i 's#^Icon=.*#Icon=utilities-terminal#' /usr/share/applications/claude-code.desktop "$HOME/Desktop/claude-code.desktop"

# Links Claude Code gives, such as sign-in, go to Chrome
mkdir -p "$HOME/.config"
cat > "$HOME/.config/mimeapps.list" <<'MIME'
[Default Applications]
x-scheme-handler/http=google-chrome.desktop
x-scheme-handler/https=google-chrome.desktop
text/html=google-chrome.desktop
MIME

# Only the NVIDIA driver's own library may be missing: Kasm adds it when the session gets a GPU
missing=$(for program in /opt/colmap/bin/colmap /opt/colmap/lib/libonnxruntime_providers_cuda.so \
        /opt/LichtFeld-Studio/build/LichtFeld-Studio /opt/LichtFeld-Studio/build/liblfs_*.so \
        /opt/LichtFeld-Studio/build/src/python/*.so /opt/LichtFeld-Studio/build/extensions/*.so* /opt/brush/brush_app; do
    LD_LIBRARY_PATH=/opt/colmap/lib:/opt/cuda12/lib ldd "$program"
done | awk '/not found/ && $1 != "libcuda.so.1"' | sort -u)
[ -z "$missing" ] || { echo "$missing"; exit 1; }
colmap help | head -3
