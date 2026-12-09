# ZMK config: Corne Choc Pro BT

Personal ZMK firmware for a Keebart Corne Choc Pro BT (6-column). The keymap is
`config/corne_choc_pro.keymap`, settings are in `config/corne_choc_pro.conf`, and
the board definition is under `boards/`.

## Building

Needs Docker. Output lands in `firmware/`.

- `make`: both halves (`left.uf2`, `right.uf2`)
- `make reset`: settings-reset firmware (`settings_reset_left.uf2`, `settings_reset_right.uf2`)

The first build sets up a ZMK workspace in the `zmk-config_workspace` Docker volume
and takes a few minutes; later builds reuse it.

## Flashing

1. Connect a half by USB and enter its bootloader: hold L1 and press BOOT on that
   half (or double-press its reset button).
2. Copy the matching `.uf2` onto the USB drive that appears. The half reboots on
   its own.
3. Repeat for the other half.

## Resetting saved settings

When split pairing or stored settings are broken: flash `settings_reset_*.uf2` to
a half, let it boot, then flash its normal firmware again. Do both halves to reset
split pairing.
