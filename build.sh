#!/bin/sh
# Runs inside the ZMK build container; use the Makefile. Usage: build.sh [reset]
set -e
cd /workspace
[ -d .west ] || west init -l config
west update -f smart
# Underglow instead of discrete LEDs, no battery blink on boot
git -C zmk-rgbled-widget checkout -q -- .
git -C zmk-rgbled-widget apply /zmk-config/patches/zmk-rgbled-widget.patch
west zephyr-export
mkdir -p /zmk-config/firmware

build() { # name board [shield]
    west build -p auto -s zmk/app -d "build/$1" -b "$2" -- \
        -DZMK_CONFIG=/workspace/config -DZMK_EXTRA_MODULES=/zmk-config ${3:+-DSHIELD=$3}
    cp "build/$1/zephyr/zmk.uf2" "/zmk-config/firmware/$1.uf2"
}

if [ "$1" = reset ]; then
    build settings_reset_left corne_choc_pro_left settings_reset
    build settings_reset_right corne_choc_pro_right settings_reset
else
    build left corne_choc_pro_left
    build right corne_choc_pro_right
fi
