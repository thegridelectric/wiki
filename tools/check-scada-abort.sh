#!/bin/bash
# check-scada-abort.sh — the OPS-736 watch, run from SessionStart.
#
# Every four days, sweeps the scada journals (gwspaceheat, gwspaceheat2)
# on the eleven house pis for a native abort: glibc heap corruption, a
# SIGABRT or SIGSEGV exit, or the "Fatal Python error" header that
# PYTHONFAULTHANDLER=1 writes in front of every thread's traceback.
# The window starts where the last clean sweep started, so no stretch of
# journal goes unread. Silent until a sweep is due.
#
# A clean sweep moves the window forward. A hit, or a pi that does not
# answer, leaves the window where it was, so the finding repeats every
# session until it is dealt with. Once a hit is recorded on OPS-736,
#   touch ~/.cache/gw-scada-abort-last
# starts the next window from now.

STAMP="$HOME/.cache/gw-scada-abort-last"
EVERY_DAYS=4
# The faulthandler rollout finished 2026-12-01 21:26 ET; a first sweep
# starts there.
FIRST_WINDOW_START=1796178360
PATTERN='Fatal Python error|corrupted|double free|status=6/ABRT|status=11/SEGV|malloc\(\)'
PIS=$(sed -n 's/^PIS="\(.*\)"$/\1/p' "$(dirname "$0")/check-patch.sh")
[ -n "$PIS" ] || { echo "Scada abort watch: could not read the pi list from check-patch.sh"; exit 0; }

now=$(date +%s)
if [ -f "$STAMP" ]; then
  since=$(stat -f %m "$STAMP")
  [ $(( (now - since) / 86400 )) -ge "$EVERY_DAYS" ] || exit 0
else
  since=$FIRST_WINDOW_START
fi

SSH="ssh -n -o BatchMode=yes -o ConnectTimeout=15"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
for pi in $PIS; do
  ( $SSH "$pi" "journalctl -u gwspaceheat -u gwspaceheat2 --since @$since --no-pager -q | grep -E '$PATTERN' | head -5" \
      > "$TMP/$pi.out" 2> "$TMP/$pi.err"; echo $? > "$TMP/$pi.rc" ) &
done
wait

hits=""; down=""
for pi in $PIS; do
  rc=$(cat "$TMP/$pi.rc")
  if [ "$rc" = 255 ]; then
    down="$down $pi"
  elif [ -s "$TMP/$pi.out" ]; then
    hits="$hits $pi"
  fi
done

window="since $(date -r "$since" '+%Y-%m-%d %H:%M')"
if [ -n "$hits" ]; then
  echo "SCADA NATIVE ABORT ($window) on:$hits. OPS-736: read the faulthandler traceback with"
  echo "  ssh <pi> journalctl -u gwspaceheat -u gwspaceheat2 --since @$since --no-pager | grep -B2 -A40 'Fatal Python error'"
  for pi in $hits; do sed "s/^/  $pi: /" "$TMP/$pi.out" | cut -c1-200; done
  echo "  Record it on OPS-736, then: touch $STAMP"
elif [ -n "$down" ]; then
  echo "Scada abort watch: could not reach$down ($window); the window stays open and the sweep repeats next session."
else
  mkdir -p "$(dirname "$STAMP")"
  touch -t "$(date -r "$now" +%Y%m%d%H%M.%S)" "$STAMP"
  echo "Scada abort watch (OPS-736): no native abort on the eleven pis $window."
fi
