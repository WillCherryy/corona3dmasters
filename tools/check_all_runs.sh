#!/bin/bash
# Read-only status of every run whose folder name starts with a prefix (default hco2decl_). Usage: bash ~/check_all_runs.sh [prefix]
P=${1:-hco2decl_}
R=${RUNS:-$HOME/corona3dmasters/src/runs}
echo "=== $(date) ===   prefix: $P   (Ubuntu up since $(uptime -s))"
echo "model processes running (all runs): $(pgrep -c corona3d_2020)"
declare -A live
for p in $(pgrep corona3d_2020); do live[$(basename "$(readlink /proc/$p/cwd)")]=$p; done
for d in "$R"/${P}*/; do
  L=$(basename "$d"); [ -f "$d/console.out" ] || continue
  age=$(( ( $(date +%s) - $(stat -c %Y "$d/console.out") ) / 60 ))
  if [ -n "${live[$L]}" ]; then
    line=$(tail -c 400 "$d/console.out" | tr '\r' '\n' | grep . | tail -n 1 | cut -c1-90)
    flag=""; [ "$age" -gt 20 ] && flag="  <-- NO OUTPUT FOR ${age} MIN: CHECK"
    echo "RUNNING  $L (for $(ps -o etime= -p ${live[$L]} | tr -d ' ')): $line$flag"
  elif grep -q "^$L," "$R/summary.csv" 2>/dev/null; then
    echo "FINISHED $L:"
    grep -E "^Number of collisions|^Collision types|^Total loss rate" "$d/console.out" | sed 's/^/           /'
  else
    echo "STOPPED  $L: not running and no summary row (interrupted?); last output $age min ago"
  fi
done
echo "finished rows in summary.csv with this prefix: $(grep -c "^$P" "$R/summary.csv" 2>/dev/null)   folders: $(ls -d "$R"/${P}* 2>/dev/null | wc -l)"
echo "backup loop running: $(pgrep -f sync_runs.sh | wc -l)"; df -h ~ | tail -n 1
