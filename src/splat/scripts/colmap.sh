#!/usr/bin/env bash
export LD_LIBRARY_PATH=/opt/colmap/lib:/opt/cuda12/lib:$LD_LIBRARY_PATH
exec /opt/colmap/bin/colmap "$@"
