#!/bin/bash
# Toggle console mode on the TV. outputs.kdl keeps it off and at x=-10000, far from the LG,
# so the cursor (focus-follows-mouse) can never wander onto it.
TV_MODEL=FireTV

out=$(niri msg --json outputs | jq -r --arg m "$TV_MODEL" 'to_entries[] | select(.value.model == $m) | "\(.key) \(.value.current_mode != null)"' | head -1)
read -r tv on <<<"$out"
[ -z "$tv" ] && { notify-send -u critical "Mode console" "TV non détectée (allumée, bonne source ?)"; exit 1; }

if [ "$on" = true ]; then
    niri msg output "$tv" off && notify-send -i input-gaming "Mode console" "TV éteinte"
else
    niri msg output "$tv" on
    niri msg action focus-monitor "$tv"   # new windows open on the focused monitor
    notify-send -i input-gaming "Mode console" "TV allumée"
    steam steam://open/bigpicture &
fi
