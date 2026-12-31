#!/bin/bash
# run-benchmarks.sh : the benchmarks of Scheme+ for TR7 (translated from examples/benchmarks of Scheme+ for Racket) :
# the four programs written five times (bench-scheme.scm , bench-scheme+.scm , bench-annotated+.scm , bench-infix+.scm ,
# bench-infix-annotated+.scm) , all converted by curly-infix2prefix4tr7 , each program run by TR7 ; a table
# of the times (the median of 3 elapsed times in ms , bench-common.sld) by benchmark and version , and the check that all the
# versions give the same results.
# Usage : ./run-benchmarks.sh [version ...]   (default : the five versions ; ex. : ./run-benchmarks.sh bench-annotated+)
#         BENCH=matrices ./run-benchmarks.sh  : only one benchmark (floats , matrices , integers , trapezoids)
# To run on a machine at rest ; on a processor with performance and efficiency cores , on a performance core
# (taskset -c 4 ./run-benchmarks.sh , see lscpu -e).
# make must have been run in the repository ; TR7 is the one given to make , or TR7=/path/of/TR7
B=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$B/../.." && pwd)                 # the directory of Scheme+ for TR7
T=$(mktemp -d)
trap 'rm -rf $T' EXIT
VERSIONS=${*:-bench-scheme bench-scheme+ bench-annotated+ bench-infix+ bench-infix-annotated+}
for v in $VERSIONS; do
  case $v in *+) ;; *) # in Scheme : for TR7 alone , without Scheme+
    "$B/scheme-alone.sh" library "$T/alone" "$B/bench-common.sld" && "$B/scheme-alone.sh" build "$T/alone" "$B/$v.scm" || exit 1
    continue ;; esac
  "$R/curly-infix2prefix4tr7" "$B/$v.scm" > "$T/$v.scm" 2> "$T/$v.log" || { echo "$v : the conversion failed"; cat "$T/$v.log"; exit 1; }
done
for v in $VERSIONS; do
  case $v in *+) "$R/tr7+" "$T/$v.scm" ;; *) "$B/scheme-alone.sh" run "$T/alone" $v ;; esac < /dev/null > $T/out.txt 2>&1
  [ $? = 0 ] && grep -q " ; " $T/out.txt || { echo "$v failed"; cat $T/out.txt; exit 1; }
  grep " ; " $T/out.txt >> $T/times.txt
done
echo "times in ms :"
awk -F' ; ' '
  { if (!($2 in seen)) { seen[$2] = 1; b[++nb] = $2 }
    if (!($1 in seenv)) { seenv[$1] = 1; v[++nv] = $1 }
    t[$2, $1] = $3 ; r[$2, $1] = $4 }
  END {
    for (i = 1; i <= nb; i++) {
      printf "  %s :\n", b[i]; same = "#t"
      for (j = 1; j <= nv; j++) { printf "    %-26s %6d\n", v[j], t[b[i], v[j]]; if (r[b[i], v[j]] != r[b[i], v[1]]) same = "#f" }
      printf "    same results : %s (%s)\n", same, r[b[i], v[1]]
    } }' $T/times.txt
