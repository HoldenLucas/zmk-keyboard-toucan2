# Plan: OS-aware keys with oskey

## Purpose

The keyboard connects to Linux, Windows, and macOS each day.
The module [oskey](https://github.com/mentaldesk/oskey) sends a different key for each OS.
This document tells how to add oskey to this config.
The owner must make a decision for each item with **[DECISION]** before the work starts.

## Status

- Not started.
- Commit `56b2c15` added a first version. Commit `6aa1e13` removed that version.
- Do not flash the `.uf2` files that are in `artifacts/` now. These files contain the first version.

## Step 1: Add the module

Time: 2 minutes.

1. In `config/west.yml`, add the remote `mentaldesk`.
2. In `config/west.yml`, add the project `oskey` at commit `503b24377f1279803e3f53255b796bfe91f4b0da`.
3. In `config/toucan.keymap`, add `#include <dt-bindings/zmk/oskey.h>`.
4. In `config/toucan.keymap`, add `#include <behaviors/oskey.dtsi>`.

This commit is the head of the oskey branch `v0.3.0`.
That branch agrees with `zmk v0.3`.
A branch can move, thus we use the commit and not the branch name.

## Step 2: Select how to set the OS [DECISION]

Select one of these options:

- **Option A:** Put three OS keys on the ADJ layer (Windows, macOS, Linux).
  After each BT change or power-up, you must push one of these keys.
- **Option B:** Each `BT_SEL n` key also sets the OS.
  One push is sufficient, but each BT profile always has the same OS.
- **Option C (recommended):** Use the two options together.
  Option B sets the OS each day. Option A corrects the OS when a profile gets a different host.

For Option B or Option C, give the OS for each BT profile.
Example: `0=mac, 1=linux, 2=windows, 3=?, 4=?`.

## Step 3: Select the OS at power-up [DECISION]

The keyboard does not keep the OS after a power-up.
It uses the value of `CONFIG_ZMK_OSKEY_DEFAULT_OS_*`.
Only the left half (central) uses this value.

1. Select the OS that you use most frequently after a power-up.
2. Put this value in `boards/shields/toucan/toucan_left.conf`.

The file `config/toucan_left.conf` is a symlink to that file.

## Step 4: Select the function of the home-row mods [DECISION]

Select one of these options:

- **Option A (swap for each OS):**
  - On macOS, S and E are Cmd. A and O are Ctrl.
  - On Windows and Linux, S and E are Ctrl. A and O are Super.
  - Thus a shortcut uses the same finger on each OS.
  - On macOS, Ctrl+C for the terminal moves to A.
- **Option B (no swap):**
  - The home-row mods do not change.
  - Only the shortcut keys and the combos change for each OS.
  - On macOS, Cmd is not on the same finger as Ctrl on Windows and Linux.

## Step 5: Make the shortcut keys OS-aware

Time: 10 minutes.

1. Change the clipboard combos:
   - Windows and Linux: `Ctrl+X`, `Ctrl+Ins`, `Shift+Ins`. These keys also operate in a terminal.
   - macOS: `Cmd+X`, `Cmd+C`, `Cmd+V`.
2. Change the swapper:
   - Windows and Linux: Alt+Tab.
   - macOS: Cmd+Tab.
3. If you use Option A from Step 4, change the hold of the `(` combo:
   - Windows and Linux: Shift+Ctrl.
   - macOS: Shift+Cmd.
4. **[DECISION]** Select more keys for the NAV layer from `behaviors/oskey.dtsi`. Examples:
   - `&ok_undo`, `&ok_redo`
   - `&ok_prev_word`, `&ok_next_word`
   - `&ok_line_start`, `&ok_line_end`

## Step 6: Build and commit

Time: 5 minutes.

1. Run `./build.sh`.
2. Make sure that `CONFIG_ZMK_OSKEY_*` is in `~/.cache/zmk-workspace/build/left/zephyr/.config`.
3. Make sure that the `os_key` nodes are in `~/.cache/zmk-workspace/build/left/zephyr/zephyr.dts`.
4. Show the diff to the owner.
5. After the owner agrees with the diff, make one commit.

## Step 7: Do a test on the keyboard

Time: 15 minutes.

1. Flash the left half with `toucan_left-seeeduino_xiao_ble-zmk.uf2`.
2. Flash the right half with `toucan_right-seeeduino_xiao_ble-zmk.uf2`.
3. If ZMK Studio changed the keymap before, use "Restore Stock Settings" in ZMK Studio.
4. On each OS, select the OS on the keyboard.
5. On each OS, do a test of copy and paste.
6. On each OS, do a test of the swapper.
7. On each OS, do a test of one shortcut with a home-row mod.

## Known limits

- The OS selection is not in flash memory. A power-up sets the OS to the default.
- oskey cannot find the host OS.
- oskey uses internal APIs of ZMK. A new ZMK release can stop the build.
- Before you change the ZMK revision, change the oskey revision to agree.
- ZMK Studio possibly cannot show the oskey behaviors. Change these keys in `config/toucan.keymap`.
