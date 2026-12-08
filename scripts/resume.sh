#!/usr/bin/env bash
# Resume everything pause.sh froze.
PAT='search-expand\.sh|vesuvius\.ink_detection|vc_grow_seg_from_seed|vc_render_tifxyz|search-run\.sh|train-overnight\.sh'
pkill -CONT -f "$PAT"
echo "Resumed $(pgrep -f "$PAT" | wc -l | tr -d ' ') Vesuvius processes."
