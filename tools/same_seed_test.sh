#!/bin/bash
# Same-seed test of the declaration code. Runs the executable made BEFORE the declaration (default ~/corona3d_2020_hco2elfix_6236607e)
# and the new executable on the SAME configuration (the _declare configs) with the SAME seed, 100 particles, and compares every output file.
# Usage: bash ~/same_seed_test.sh [LSA|HSA]       (about 1 minute; reads the project, writes only to ~/same_seed_test_<set>)
SET=${1:-LSA}
S=${S:-$HOME/corona3dmasters/src}; OLD=${OLD:-$HOME/corona3d_2020_hco2elfix_6236607e}; NEW=${NEW:-$S/corona3d_2020}
if [ "$SET" = HSA ]; then CFG=corona3d_2020_HSA_declare.cfg; HOTH=Hot_H_HSA.cfg; else CFG=corona3d_2020_declare.cfg; HOTH=Hot_H.cfg; fi
W=$HOME/same_seed_test_$SET; rm -rf "$W"; mkdir -p "$W"
echo "old executable: $(md5sum "$OLD" | cut -c1-8)   new executable: $(md5sum "$NEW" | cut -c1-8)   config: $CFG   seed 7, 100 particles"
for t in old new; do
  d=$W/$t; mkdir -p "$d/output"; cp -r "$S/inputs" "$d/inputs"
  sed -e 's/^num_testparts[[:space:]].*/num_testparts   100/' "$S/$CFG" > "$d/corona3d_2020.cfg"
  cp "$S/$HOTH" "$d/Hot_H.cfg"; cp "$S/Hot_O.cfg" "$d/Hot_O.cfg"; echo 7 > "$d/rng_seed"
done
( cd "$W/old" && "$OLD" > console.out 2>&1 ) &
( cd "$W/new" && "$NEW" > console.out 2>&1 ) &
wait
echo "files in output/: old $(ls "$W/old/output" | wc -l), new $(ls "$W/new/output" | wc -l)"
if diff -rq "$W/old/output" "$W/new/output" > "$W/diff.txt"; then echo "RESULT: all output files IDENTICAL between the old and the new executable"; else echo "RESULT: DIFFERENCES:"; head "$W/diff.txt"; fi
if diff <(grep -v "^Collision types" "$W/old/console.out") <(grep -v "^Collision types" "$W/new/console.out") > /dev/null; then echo "console output identical except the added 'Collision types' line"; else echo "CONSOLE DIFFERS"; fi
grep -E "^Number of collisions|^Total loss rate" "$W/old/console.out" | sed 's/^/  old: /'
grep -E "^Number of collisions|^Collision types|^Total loss rate" "$W/new/console.out" | sed 's/^/  new: /'
