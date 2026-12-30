#!/usr/bin/env bash
export LD_LIBRARY_PATH=/opt/cuda12/lib:$LD_LIBRARY_PATH
exec /opt/LichtFeld-Studio/build/LichtFeld-Studio "$@"
