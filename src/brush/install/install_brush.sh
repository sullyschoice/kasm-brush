#!/usr/bin/env bash
# Installs the prebuilt Brush Linux release from https://github.com/ArthurBrussee/brush
set -ex

BRUSH_VERSION=${BRUSH_VERSION:-latest}
ASSET=brush-app-x86_64-unknown-linux-gnu.tar.xz

apt-get update
apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        xz-utils \
        libvulkan1 \
        mesa-vulkan-drivers \
        vulkan-tools \
        libegl1 \
        libgl1 \
        libx11-6 \
        libx11-xcb1 \
        libxcursor1 \
        libxi6 \
        libxrandr2 \
        libxkbcommon0 \
        libxkbcommon-x11-0 \
        libwayland-client0 \
        libgtk-3-0 \
        xdg-desktop-portal-gtk \
        zenity

if [ "$BRUSH_VERSION" = "latest" ]; then
    URL="https://github.com/ArthurBrussee/brush/releases/latest/download/${ASSET}"
else
    URL="https://github.com/ArthurBrussee/brush/releases/download/${BRUSH_VERSION}/${ASSET}"
fi

TMP=$(mktemp -d)
curl -fsSL -o "$TMP/$ASSET" "$URL"
curl -fsSL -o "$TMP/$ASSET.sha256" "$URL.sha256"
(cd "$TMP" && echo "$(awk '{print $1}' "$ASSET.sha256")  $ASSET" | sha256sum -c -)

mkdir -p /opt/brush
cp "$(dirname "$0")/launcher.sh" /opt/brush/launcher.sh && chmod +x /opt/brush/launcher.sh
tar -xJf "$TMP/$ASSET" -C /opt/brush --strip-components=1
rm -rf "$TMP"
chmod +x /opt/brush/brush_app
ln -sf /opt/brush/brush_app /usr/local/bin/brush

# NVIDIA Vulkan ICD: the NVIDIA container runtime mounts the driver libraries but not always the ICD json
mkdir -p /usr/share/vulkan/icd.d
if [ ! -f /usr/share/vulkan/icd.d/nvidia_icd.json ] && [ ! -f /etc/vulkan/icd.d/nvidia_icd.json ]; then
cat > /usr/share/vulkan/icd.d/nvidia_icd.json <<'JSON'
{
    "file_format_version" : "1.0.1",
    "ICD": {
        "library_path": "libGLX_nvidia.so.0",
        "api_version" : "1.3"
    }
}
JSON
fi

# Desktop shortcut
cat > /usr/share/applications/brush.desktop <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Brush
Comment=3D reconstruction with Gaussian splatting
Exec=/opt/brush/launcher.sh
Icon=applications-graphics
Terminal=false
Categories=Graphics;3DGraphics;
DESKTOP
cp /usr/share/applications/brush.desktop $HOME/Desktop/brush.desktop
chmod +x $HOME/Desktop/brush.desktop

chown -R 1000:1000 /opt/brush
apt-get clean
rm -rf /var/lib/apt/lists/*
