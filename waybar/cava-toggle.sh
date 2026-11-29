#!/bin/bash
state_file="/tmp/waybar_cava_on"

if [ -f "$state_file" ]; then
    rm "$state_file"     # off
else
    touch "$state_file"  # on
fi
