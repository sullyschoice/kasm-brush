# Sourced by launchers of programs that can't run without an NVIDIA GPU.
need_gpu() {
    nvidia-smi -L 2>/dev/null | grep -q GPU && return
    zenity --error --title "$1" --width 420 \
        --text "$1 needs an NVIDIA GPU, and this session doesn't have one. Set the GPU count of the workspace to 1 in Kasm."
    exit 1
}
