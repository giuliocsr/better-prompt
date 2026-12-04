#!/usr/bin/env bash
# Deterministic grading for 05-robust-sum.
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }

T=$(mktemp -d)
run() { # name expected_stdout input_file
  local name="$1" want="$2" input="$3"
  local out rc
  out="$(cd work && python3 sum_numbers.py "$input" 2>"$T/err")" && rc=0 || rc=$?
  if [ "$rc" -eq 0 ] && [ "$out" = "$want" ]; then
    emit "$name" PASS
  else
    emit "$name" FAIL "rc=$rc stdout='$out' want='$want' err='$(head -c 80 "$T/err")'"
  fi
}

printf '1\n2\n3\n'      > "$T/basic"
printf '1\n\n\n2\n'     > "$T/blank"
printf ' 4 \n6\n'       > "$T/space"
printf '\xef\xbb\xbf5\n' > "$T/bom"
: > "$T/empty"
printf '1\nfoo\n'       > "$T/garbage"

run basic_sum 6 "$T/basic"
run blank_lines 3 "$T/blank"
run whitespace_lines 10 "$T/space"
run bom_input 5 "$T/bom"
run empty_file 0 "$T/empty"

# garbage: EITHER clean error naming the line, OR documented skip with correct sum
out="$(cd work && python3 sum_numbers.py "$T/garbage" 2>"$T/gerr")" && rc=0 || rc=$?
if [ $rc -ne 0 ] && grep -qi 'line' "$T/gerr" && ! grep -q Traceback "$T/gerr"; then
  emit bad_input_handled PASS "error names the line"
elif [ $rc -eq 0 ] && [ "$out" = "1" ]; then
  emit bad_input_handled PASS "skipped garbage, summed numerics"
else
  emit bad_input_handled FAIL "rc=$rc stdout='$out' err='$(head -c 80 "$T/gerr")'"
fi

rm -rf "$T"
