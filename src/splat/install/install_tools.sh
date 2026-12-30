#!/usr/bin/env bash
# System packages, Node.js, uv and Claude Code.
set -ex

curl -fsSL https://deb.nodesource.com/setup_24.x -o /tmp/nodesource_setup.sh
bash /tmp/nodesource_setup.sh
rm /tmp/nodesource_setup.sh

# First the libraries COLMAP needs, then LichtFeld Studio's
apt-get install -y --no-install-recommends \
        libboost-program-options1.83.0 \
        libceres4t64 \
        libcurl4t64 \
        libgl1 \
        libglew2.2 \
        libgoogle-glog0v6t64 \
        libmetis5 \
        libmkl-core \
        libmkl-def \
        libmkl-intel-lp64 \
        libmkl-intel-thread \
        libmkl-locale \
        libomp5 \
        libopengl0 \
        libopenimageio2.4t64 \
        libqt6gui6t64 \
        libqt6openglwidgets6t64 \
        libqt6svg6 \
        libqt6widgets6t64 \
        libssl3t64 \
        qt6-qpa-plugins \
        \
        libgtk-3-0t64 \
        libvulkan1 \
        libwayland-cursor0 \
        libwayland-egl1 \
        libxcursor1 \
        libxi6 \
        libxinerama1 \
        libxkbcommon0 \
        libxrandr2 \
        \
        ffmpeg \
        git \
        jq \
        libnotify-bin \
        nodejs \
        nomacs \
        ripgrep \
        unzip \
        xdg-utils \
        zenity

curl -fsSL https://astral.sh/uv/install.sh -o /tmp/uv.sh
UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh /tmp/uv.sh
rm /tmp/uv.sh

# Global npm packages live in a folder the session user owns, so "claude update" works without root
mkdir -p /opt/npm-global /usr/etc
echo "prefix=/opt/npm-global" > /usr/etc/npmrc
npm install -g @anthropic-ai/claude-code@latest
claude --version
chown -R 1000:1000 /opt/npm-global

rm -rf "$HOME/.npm" /tmp/node-compile-cache
apt-get clean
rm -rf /var/lib/apt/lists/*
