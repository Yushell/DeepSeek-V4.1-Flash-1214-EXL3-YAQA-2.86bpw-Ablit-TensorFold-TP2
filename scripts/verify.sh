#!/usr/bin/env bash
# Acceptance gates for a running DeepSeek-V4.1-Flash-1214 lane.
# Run from the patched MiaAI-Lab v1.6.1 recipe checkout (its tools/ are used here):
#   BASE=http://127.0.0.1:8888 ./scripts/verify.sh          # fast gates, about 4 min
#   BASE=http://127.0.0.1:8888 ./scripts/verify.sh --deep   # also 136K/505K prefill and a 432K needle, about 12 min
# Artifacts go to $OUT (default ./verify-out).
set -uo pipefail

BASE=${BASE:-http://127.0.0.1:8888}
export MODEL=${MODEL:-DeepSeek-V4.1-Flash-1214}
export API_URL=${API_URL:-$BASE}
export PORT=${PORT:-8888}
OUT=${OUT:-./verify-out}
DEEP=0
[[ "${1:-}" == "--deep" ]] && DEEP=1
[[ "${1:-}" == "-h" || "${1:-}" == "--help" ]] && { sed -n '2,6p' "$0"; exit 0; }
mkdir -p "$OUT"

run() {
  echo "== $*"
  "$@"
  echo "-- rc=$?"
}

run python3 -I tools/smoke.py --model "$MODEL" --json "$OUT/smoke.json"
run python3 tools/toolcheck.py
run python3 tools/anthropiccheck.py
run python3 tools/prompt_reuse.py 40000 --require-counter
run python3 tools/validate.py "$BASE" --model "$MODEL" --save "$OUT/validate.json"
run python3 tools/vision_order.py
run python3 -I tools/exact.py record --out "$OUT/exact.json" --label verify

if (( DEEP )); then
  SALT=$(date +%Y%m%d)
  run python3 -I tools/bench.py --url "$BASE" --model "$MODEL" --suite prefill \
      --prefill-sizes 136k,505k --reps 1 --salt "$SALT" --out "$OUT/prefill-deep.json" --label verify-deep
  run python3 -I tools/bench.py --url "$BASE" --model "$MODEL" --suite needle \
      --needle-sizes 432k --depths 0.5 --salt "$SALT" --out "$OUT/needle-432k.json" --label verify-needle
fi

echo "done. artifacts in $OUT"
echo "note: a fresh-salt exact.py run can fail the resume_2/resume_3 cache checks when the random salt puts the suffix"
echo "      change a few tokens before the 16-token save grid; rerun with --like <a passing record> to confirm."
