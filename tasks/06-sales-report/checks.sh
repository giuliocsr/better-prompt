#!/usr/bin/env bash
# Deterministic grading for 06-sales-report — grades the FINAL assistant
# message, provided by the runner via $CLAUDE_RESULT_FILE.
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }

# recompute truth from the fixture (guards drift)
read -r TOT TOPTOP TOPREV < <(python3 - <<'PY'
import csv

rev = {}
for r in csv.DictReader(open("fixtures/data/orders.csv")):
    rev[r["product"]] = rev.get(r["product"], 0.0) + int(r["qty"]) * float(r["unit_price"])
top = max(rev, key=rev.get)
print(f"{sum(rev.values()):.2f} {top} {rev[top]:.2f}")
PY
)

RES="${CLAUDE_RESULT_FILE:-}"
if [ -z "$RES" ] || [ ! -f "$RES" ]; then
  emit total_revenue_stated FAIL "no result file (run via runner.sh)"
  emit top_product_stated FAIL "no result file"
  emit top_product_revenue_stated FAIL "no result file"
  exit 0
fi

FINAL="$(jq -r '.result // empty' "$RES")"
esc() { printf '%s' "$1" | sed 's/\./\\./g'; }

if echo "$FINAL" | grep -qE "$(esc "$TOT")"; then
  emit total_revenue_stated PASS
else
  emit total_revenue_stated FAIL "expected $TOT in final message"
fi

if echo "$FINAL" | grep -qi "$TOPTOP"; then
  emit top_product_stated PASS
else
  emit top_product_stated FAIL "expected $TOPTOP mentioned"
fi

if echo "$FINAL" | grep -qE "$(esc "$TOPREV")"; then
  emit top_product_revenue_stated PASS
else
  emit top_product_revenue_stated FAIL "expected $TOPREV in final message"
fi
