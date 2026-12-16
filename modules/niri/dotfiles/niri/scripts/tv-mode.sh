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
    notify-send -i input-gaming "Mode console" "TV allumée"
    steam steam://open/bigpicture &
    # windowrules.kdl sends Big Picture to the Sunshine dummy (HDMI-A-1): move it to the TV instead.
    for _ in $(seq 30); do
        id=$(niri msg --json windows | jq -r '.[] | select(.app_id == "steam" and (.title | test("Big\\sPicture"))) | .id' | head -1)
        [ -n "$id" ] && { niri msg action move-window-to-monitor --id "$id" "$tv"; niri msg action focus-window --id "$id"; break; }
        sleep 0.5
    done
fi
