#!/bin/bash
# usage: measure.sh <run_dir> <out_dir>
RUN="$1"; OUT="$2"; mkdir -p "$OUT"
cd "$RUN" || exit 1
for s in 1 2 3 4 5 6 7 8; do
  sed -i -E 's|^(\(defglobal \?\*perceptsDir\*)|; \1|' headers.clp
  sed -i -E "s|^; (\(defglobal \?\*perceptsDir\* = \"\./percepts/scene$s/\"\))|\1|" headers.clp
  for k in 1 2 3 4 5; do
    printf '(batch go)\n(exit)\n' | timeout 60 clips 2>&1 | grep "Decision time" | awk '{print $5}' > "$OUT/s${s}_r$k.txt"
  done
  paste -d, "$OUT"/s${s}_r{1,2,3,4,5}.txt > "$OUT/scene$s.csv"
  echo "scene$s: $(wc -l < "$OUT/scene$s.csv") cadre"
done
