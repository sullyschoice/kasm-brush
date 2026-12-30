#!/usr/bin/env bash
# Opens InfiniSplat v3. The first time, it downloads the model files.
. /opt/splat/scripts/need_gpu.sh
TITLE="InfiniSplat v3"
export INFINISPLAT_WEIGHTS=${INFINISPLAT_WEIGHTS:-$HOME/InfiniSplat/checkpoints}
URL=http://localhost:${INFINISPLAT_PORT:-7860}/

if curl -fso /dev/null "$URL"; then
    exec google-chrome --new-window "$URL"
fi
exec 8>/tmp/infinisplat-launcher.lock
flock -n 8 || exit 0
[ -n "$SPLATANYTHING_DEVICE" ] || need_gpu "$TITLE"

GET=/opt/splat/scripts/infinisplat_weights.sh
if ! $GET --check; then
    FREE=$(($(df --output=avail -B1G "$HOME" | tail -1)))
    zenity --question --title "$TITLE" --width 480 --icon=dialog-information \
        --ok-label "Download" --cancel-label "Not now" --text "\
InfiniSplat needs its model files, 16.5 GB. This happens once if the workspace has a persistent profile, and continues where it stopped if it's interrupted. You have $FREE GB free.

InfiniSplat is free for personal use, research and evaluation. A company or other organization must <a href=\"https://github.com/zju3dv/InfiniSplat/blob/main/LICENSE\">register first</a>, also free." 8>&- || exit 0
    $GET | zenity --progress --auto-close --auto-kill --title "$TITLE" --width 420 --text "Starting the download…" 8>&-
    if ! $GET --check; then
        zenity --error --title "$TITLE" --width 420 8>&- \
            --text "The download didn't finish. Check the internet connection and disk space, then open InfiniSplat again to continue."
        exit 1
    fi
fi

# In a terminal, so closing the window stops it and frees the GPU
xfce4-terminal --disable-server --title="$TITLE (close to stop)" -x /opt/splat/scripts/infinisplat_server.sh 8>&- &
for _ in $(seq 180); do
    curl -fso /dev/null "$URL" && exec google-chrome --new-window "$URL" 8>&-
    kill -0 $! 2>/dev/null || exit 1
    sleep 1
done
