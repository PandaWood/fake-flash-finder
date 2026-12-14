# Shared helper: prints f3-style progress with backspace redraws.
# usage: progress <seconds> <speed-label>
progress() {
  total=$1; speed=$2; steps=$((total * 4)); i=0; prev=0
  while [ $i -le $steps ]; do
    pct=$(awk -v i=$i -v n=$steps 'BEGIN{printf "%.2f", i*100/n}')
    left=$(( (steps - i) / 4 ))
    line="$pct% -- $speed -- ${left}s"
    n=$prev; while [ $n -gt 0 ]; do printf '\b'; n=$((n-1)); done
    printf '%s' "$line"
    prev=${#line}
    i=$((i+1)); sleep 0.25
  done
  n=$prev; while [ $n -gt 0 ]; do printf '\b \b'; n=$((n-1)); done
}
