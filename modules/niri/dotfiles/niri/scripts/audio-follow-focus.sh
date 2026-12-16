#!/bin/bash
# Route sound to the monitor that has focus (HDMI/DP audio, one card profile at a time).
# Started by tv-mode.sh while the TV is on.

# Switch the card profile whose port belongs to the monitor with this EDID model name.
route_to() {
    pactl -f json list cards | jq -r --arg m "$1" '.[] | .name as $c | .ports[]
        | select(.properties["device.product.name"] == $m)
        | "\($c) \(.profiles | map(select(test("stereo"))) | .[0])"' | head -1 |
    { read -r card profile && [ -n "$profile" ] && pactl set-card-profile "$card" "$profile"; }
}

# "once": route to the current focus and exit (used by tv-mode.sh when the TV goes off)
[ "$1" = once ] && { route_to "$(niri msg --json focused-output | jq -r .model)"; exit; }

last=
niri msg --json event-stream | jq --unbuffered -c 'select(.WorkspaceActivated.focused == true)' |
while read -r _; do
    model=$(niri msg --json focused-output | jq -r .model)
    [ "$model" = "$last" ] && continue
    last=$model
    route_to "$model"
done
