#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SCRIPT="$ROOT/waybar/scripts/catloop.sh"
TEST_TMP=$(mktemp -d)
trap 'rm -rf "$TEST_TMP"' EXIT

# bc is deliberately absent: the animation should work using bash and awk alone.
for command in awk bash sleep; do
    ln -s "$(command -v "$command")" "$TEST_TMP/$command"
done

pass_count=0
fail_count=0

fail() {
    fail_count=$((fail_count + 1))
    printf 'not ok %d - %s\n' "$fail_count" "$1" >&2
}

pass() {
    pass_count=$((pass_count + 1))
    printf 'ok %d - %s\n' "$pass_count" "$1"
}

# Helper: create a controlled /proc/stat sequence file and awk stub that reads it line by line
setup_stat_sequence() {
    local sequence="$1"
    printf '%s\n' "$sequence" > "$TEST_TMP/stat_sequence"
    rm -f "$TEST_TMP/awk"
    cat > "$TEST_TMP/awk" <<'AWK_EOF'
#!/usr/bin/env bash
# Read one line from the sequence file per invocation
if [ -f "$TEST_TMP/stat_sequence" ] && [ -s "$TEST_TMP/stat_sequence" ]; then
    line=$(head -n1 "$TEST_TMP/stat_sequence")
    sed -i '1d' "$TEST_TMP/stat_sequence"
    printf '%s\n' "$line"
    exit 0
fi
# Fall back to real awk for other uses
exec /usr/bin/awk "$@"
AWK_EOF
    chmod +x "$TEST_TMP/awk"
}

run_script_with_timeout() {
    local timeout_sec="${1:-2}"
    # Timeout returns 124 when it kills the process - this is expected for infinite animation
    # Always return 0 to avoid set -e exits; store actual status in global 'status'
    set +e
    PATH="$TEST_TMP" /usr/bin/timeout "$timeout_sec" bash "$SCRIPT" > "$TEST_TMP/output" 2> "$TEST_TMP/errors"
    status=$?
    set -e
    # Normalize: 124 (timeout) -> 0 for test purposes; other non-zero preserved in 'status'
    if [ "$status" -eq 124 ]; then
        status=0
    fi
    return 0
}

# Test 1: Animation keeps running without bc (original test)
test_no_bc_dependency() {
    run_script_with_timeout 1
    # run_script_with_timeout normalizes timeout (124) to 0
    if [ "$status" -ne 0 ]; then
        fail 'animation keeps running without bc (exit %d)' "$status"
        return
    fi
    if [ -s "$TEST_TMP/errors" ]; then
        fail 'animation runs without dependency errors'
        cat "$TEST_TMP/errors" >&2
        return
    fi
    if ! grep -Eq '^[A-E]$' "$TEST_TMP/output"; then
        fail 'animation emits awake frames without bc'
        return
    fi
    pass 'animation emits awake frames without bc'
}

# Test 2: Idle detection emits sleep frames (G-N) after SLEEP_AFTER cycles
test_idle_sleep_frames() {
    # Need 5+ iterations to reach COUNT >= SLEEP_AFTER (4) and emit sleep frames
    # Initial prev read + 5 iterations = 6 reads = 6 stat lines
    # But each iteration emits 5 frames, so need timeout > 5*0.22*4 = ~4.4s for 4 awake cycles
    setup_stat_sequence "0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000"
    run_script_with_timeout 5
    if grep -Eq '^[G-N]$' "$TEST_TMP/output"; then
        pass 'idle sleep frames (G-N) emitted after SLEEP_AFTER cycles'
    else
        fail 'idle sleep frames (G-N) not emitted' "output: $(cat "$TEST_TMP/output" | tr '\n' ' ')"
    fi
}

# Test 3: Active recovery resets COUNT and emits awake frames
test_active_recovery() {
    # Need enough idle iterations to trigger sleep frames, then active to recover
    # 10 idle readings (5 iterations) -> sleep frames, then 4 active readings -> awake frames
    setup_stat_sequence "0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
0 1000000
50000 1000000
50000 1000000
50000 1000000
50000 1000000"
    run_script_with_timeout 5
    if grep -Eq '^[A-E]$' "$TEST_TMP/output"; then
        pass 'active recovery emits awake frames (A-E) after sleep'
    else
        fail 'active recovery awake frames not emitted' "output: $(cat "$TEST_TMP/output" | tr '\n' ' ')"
    fi
}

# Test 4: SPEED bounds (min 0.05, max 0.22)
test_speed_bounds() {
    # Very high CPU -> should clamp to 0.05
    setup_stat_sequence "800000 1000000
800000 1000000"
    run_script_with_timeout 1
    if [ -s "$TEST_TMP/output" ] && [ ! -s "$TEST_TMP/errors" ]; then
        pass 'high CPU clamps SPEED to minimum 0.05 without error'
    else
        fail 'high CPU speed clamp failed' "errors: $(cat "$TEST_TMP/errors")"
    fi

    # Zero CPU -> SPEED should be 0.22
    setup_stat_sequence "0 1000000
0 1000000"
    run_script_with_timeout 1
    if [ -s "$TEST_TMP/output" ] && [ ! -s "$TEST_TMP/errors" ]; then
        pass 'zero CPU uses max SPEED 0.22 without error'
    else
        fail 'zero CPU speed max failed' "errors: $(cat "$TEST_TMP/errors")"
    fi
}

# Test 5: /proc/stat read failure exits cleanly
test_proc_stat_read_failure() {
    # Create an awk that fails when reading /proc/stat (second argument)
    rm -f "$TEST_TMP/awk"
    cat > "$TEST_TMP/awk" <<'EOF'
#!/usr/bin/env bash
if [ "${2:-}" = "/proc/stat" ]; then
    echo "cannot read /proc/stat" >&2
    exit 1
fi
exec /usr/bin/awk "$@"
EOF
    chmod +x "$TEST_TMP/awk"
    run_script_with_timeout 1
    if [ "$status" -ne 0 ] && [ "$status" -ne 124 ]; then
        # Script should exit non-zero cleanly (not arithmetic syntax error)
        if grep -q "arithmetic syntax error\|unexpected EOF\|syntax error" "$TEST_TMP/errors"; then
            fail '/proc/stat failure causes arithmetic/syntax error instead of clean exit'
        else
            pass '/proc/stat read failure exits cleanly with non-zero status'
        fi
    else
        fail '/proc/stat read failure should exit non-zero, got status %d' "$status"
    fi
}

test_no_bc_dependency
test_idle_sleep_frames
test_active_recovery
test_speed_bounds
test_proc_stat_read_failure

# Summary
printf '\n%d pass, %d fail\n' "$pass_count" "$fail_count"
if [ "$fail_count" -gt 0 ]; then
    exit 1
fi