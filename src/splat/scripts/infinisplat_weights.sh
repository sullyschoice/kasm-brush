#!/usr/bin/env bash
# Gets InfiniSplat's model files. Prints progress for zenity. --check exits 0 when they are all there.
DIR=${INFINISPLAT_WEIGHTS:-$HOME/InfiniSplat/checkpoints}
BASE=${INFINISPLAT_SOURCE:-https://huggingface.co/ritianyu/SplatAnything/resolve/cea57139b63da978424b5faca31e06573261215e}
# name, SHA-256
FILES=${INFINISPLAT_FILES:-"\
skyseg.onnx ab9c34c64c3d821220a2886a4a06da4642ffa14d5b30e8d5339056a089aa1d39
worldmirror2.safetensors 0e37dcf97576b1d8d9ef16faf3f6fb57bfd1d02e287255d5540117e229077795
SplatAnything.ckpt acbb2544cc213a78ecad3ad1f4b88f4a751831a056433331738c30d7b13b3c5c"}

if [ "$1" = --check ]; then
    while read -r name _; do [ -s "$DIR/$name" ] || exit 1; done <<< "$FILES"
    exit 0
fi

mkdir -p "$DIR"
TOTAL=${INFINISPLAT_BYTES:-16560000000}
while read -r name sum; do
    [ -s "$DIR/$name" ] && continue
    echo "# Downloading $name…"
    # Unfinished files are called .part, so an interrupted download is never used
    curl -fsSL --retry 10 --retry-all-errors -C - -o "$DIR/$name.part" "$BASE/$name" &
    while kill -0 $! 2>/dev/null; do
        echo $(($(du -cb "$DIR"/* 2>/dev/null | tail -1 | cut -f1) * 98 / TOTAL))
        sleep 2
    done
    wait $! || exit 1
    echo "# Checking $name…"
    if ! echo "$sum  $DIR/$name.part" | sha256sum -c --status -; then
        rm "$DIR/$name.part"
        exit 1
    fi
    mv "$DIR/$name.part" "$DIR/$name"
done <<< "$FILES"
echo 100
