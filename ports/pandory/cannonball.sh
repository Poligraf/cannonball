#!/bin/sh
# CannonBall (OutRun engine) launcher for Pandory DX.
# Lives in <card>/roms_pandory/scripts/; the game is in <card>/pandory/cannonball/.
# Log: <game folder>/cannonball.log (an empty file named "nolog" in the game folder turns it off).
BIN_NAME="cannonball"
GAME_DIR=""
for DIR in \
    "/media/usb0/pandory/cannonball" \
    "/media/sdcard/pandory/cannonball" \
    "/mnt/sdcard/pandory/cannonball" \
    "/media/mmcblk1p1/pandory/cannonball"
do
    if [ -x "${DIR}/${BIN_NAME}" ]; then GAME_DIR="$DIR"; break; fi
done
if [ -z "$GAME_DIR" ]; then echo "ERROR: Could not find ${BIN_NAME}" >&2; exit 1; fi
cd "$GAME_DIR" || exit 1

if [ -e "${GAME_DIR}/nolog" ]; then LOG=/dev/null; else LOG="${GAME_DIR}/cannonball.log"; fi

for GOV in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    { echo performance > "$GOV"; } 2>/dev/null
done
echo "governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)" > "$LOG"
echo "stack limit: $(ulimit -s), $(grep -E 'MemAvailable|MemFree' /proc/meminfo 2>/dev/null | head -1)" >> "$LOG"

# Sound: the stock sound setup, then the stock card. SDL's "default" can be busy on this box.
[ -x /usr/bin/av_config_hp.sh ] && /usr/bin/av_config_hp.sh --set-playback internal >/dev/null 2>&1
amixer cset name='Playback Path' 'HP' >/dev/null 2>&1
AUDIODEV=internal; export AUDIODEV
HOLD=""
for P in $(fuser /dev/snd/pcmC*p 2>/dev/null); do   # BusyBox fuser: no -v
    case "$P" in *[!0-9]*) continue;; esac
    HOLD="$HOLD $P($(cat /proc/$P/comm 2>/dev/null))"
done
echo "audio: /tmp/alsa_device.cfg = $(cat /tmp/alsa_device.cfg 2>/dev/null), AUDIODEV=$AUDIODEV, card held by:${HOLD:- nobody}" >> "$LOG"
echo "volume: mixer at $(amixer cget name='Master Playback Volume' 2>/dev/null | sed -n 's/.*: values=//p')" >> "$LOG"

# ROMs: OutRun Revision B files go in <game folder>/roms/ (see README.txt). Say what is there.
echo "roms: $(ls roms 2>/dev/null | wc -l) files in ${GAME_DIR}/roms" >> "$LOG"

# Picture: integer scale when it gives a big enough picture, else fit. PANDORY_SCALE=integer|fit|stretch overrides.
# export PANDORY_SCALE=fit

HOME="$GAME_DIR" "./${BIN_NAME}" "$@" >> "$LOG" 2>&1
EXIT_CODE=$?
echo "${BIN_NAME} exit code: $EXIT_CODE (128 + n: killed by signal n)" >> "$LOG"
unset BIN_NAME GAME_DIR DIR GOV LOG HOLD P
exit "$EXIT_CODE"
