#!/usr/bin/env bash
. /opt/splat/scripts/need_gpu.sh
need_gpu "LichtFeld Studio"
cd "$HOME" || exit 1
exec /opt/splat/scripts/lichtfeld.sh "$@"
