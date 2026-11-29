#! /bin/bash

bar=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
gap=" "
framerate=60
hide_after=1
state_file="/tmp/waybar_cava_on"

hide_frames=$((framerate * hide_after))

config_file="/tmp/waybar_cava_config"
cat > "$config_file" <<EOF
[general]
bars = 40
framerate = $framerate

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOF

while true; do
    # OFF: hide the module (empty line) and wait until toggled on
    if [ ! -f "$state_file" ]; then
        echo ""
        while [ ! -f "$state_file" ]; do sleep 0.2; done
    fi

    # ON: run cava, bail out of the loop as soon as the flag disappears
    silent=0
    while read -r line; do
        [ -f "$state_file" ] || break

        if [[ -z "${line//[0;]/}" ]]; then
            silent=$((silent + 1))
        else
            silent=0
        fi

        if [ "$silent" -gt "$hide_frames" ]; then
            echo ""
            continue
        fi

        out="${line//;/$gap}"
        for i in {0..7}; do
            out="${out//$i/${bar[$i]}}"
        done
        echo "$out"
    done < <(cava -p "$config_file")

    echo ""   # make sure the module is hidden when we leave the loop
done
