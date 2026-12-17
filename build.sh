#!/bin/sh
# Runs inside the ZMK build container; use the Makefile. Usage: build.sh [reset|log]
set -e
cd /workspace
[ -d .west ] || west init -l config
west update -f smart
# Underglow instead of discrete LEDs, no battery blink on boot
git -C zmk-rgbled-widget checkout -q -- .
git -C zmk-rgbled-widget apply /zmk-config/patches/zmk-rgbled-widget.patch
# Backport of Zephyr PR #123292 (issue #123290): after macOS rejects the left's
# connection-parameter request, a stale collision flag makes the controller treat
# the LE Ping reply as unexpected when it overlaps a channel map update. The left
# then drops the Mac link with reason 0x24 (red/blue flash every few hours).
# Remove once ZMK ships a Zephyr that contains the fix.
git -C zephyr checkout -q -- .
git -C zephyr apply /zmk-config/patches/zephyr.patch
west zephyr-export
mkdir -p /zmk-config/firmware

build() { # name board [shield] [snippet] [extra cmake args]
    west build -p auto -s zmk/app -d "build/$1" -b "$2" ${4:+-S $4} -- \
        -DZMK_CONFIG=/workspace/config -DZMK_EXTRA_MODULES=/zmk-config ${3:+-DSHIELD=$3} $5
    cp "build/$1/zephyr/zmk.uf2" "/zmk-config/firmware/$1.uf2"
}

if [ "$1" = log ]; then
    build left_log corne_choc_pro_left "" zmk-usb-logging -DCONFIG_ZMK_LOG_LEVEL_DBG=y
elif [ "$1" = reset ]; then
    build settings_reset_left corne_choc_pro_left settings_reset
    build settings_reset_right corne_choc_pro_right settings_reset
else
    build left corne_choc_pro_left
    build right corne_choc_pro_right
fi
