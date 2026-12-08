#!/bin/bash
# check-silences.sh — session-start reminder of alerter-silenced houses.
# Reads the alerter's silences file on the alerts box
# (gridworks-infra/alerts/instance-README.md "To silence alerts from a
# house") and prints the SilencedGNodeAliases list. A silenced house
# pages nobody, so a silence left in place hides a dead house; this
# prints it in every session until the list is empty.
#
# The day's marker caches an EMPTY result only: a clean day costs one
# ssh in its first session. Any silence re-reads the box every session.
# An unreachable box prints "not checked" and writes no marker.

MARKER="$HOME/.cache/gw-silences-check-$(date +%Y%m%d)"
if [ -f "$MARKER" ] && [ ! -s "$MARKER" ]; then
  echo "Alerter silences: none (checked at $(date -r "$MARKER" +%H:%M))"
  exit 0
fi
mkdir -p "$HOME/.cache"

FILE=/home/alerter/.config/gridworks/alerter/hw1.alerts-gw.hack.alert.silences-000.json
LIST=$(ssh -o BatchMode=yes -o ConnectTimeout=6 alerter \
  "python3 -c 'import json,sys; print(\"\n\".join(json.load(open(sys.argv[1]))[\"SilencedGNodeAliases\"]))' $FILE" 2>/dev/null)
rc=$?
if [ "$rc" != 0 ]; then
  echo "Alerter silences: not checked (alerts box unreachable or file unreadable; the next session checks again)"
  exit 0
fi

if [ -z "$LIST" ]; then
  : > "$MARKER"
  echo "Alerter silences: none (checked at $(date +%H:%M))"
  exit 0
fi

echo "$LIST" > "$MARKER"
echo "Alerter silences: these houses are SILENCED (no pages until unsilenced; edit the list on the alerts box, see gridworks-infra/alerts/instance-README.md \"To silence alerts from a house\"):"
echo "$LIST" | sed 's/^/  - /'
