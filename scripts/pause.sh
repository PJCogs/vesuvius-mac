#!/usr/bin/env bash
# Pause every Vesuvius job on this Mac at once (training and search). The jobs
# freeze where they are and release the CPU and GPU within a second or two;
# their memory stays reserved. Nothing is lost. Undo with resume.sh.
PAT='search-expand\.sh|vesuvius\.ink_detection|vc_grow_seg_from_seed|vc_render_tifxyz|search-run\.sh|train-overnight\.sh'
n=$(pgrep -f "$PAT" | wc -l | tr -d ' ')
pkill -STOP -f "$PAT"
echo "Paused $n Vesuvius processes. Resume with: bash ~/Projects/vesuvius-mac/scripts/resume.sh"
