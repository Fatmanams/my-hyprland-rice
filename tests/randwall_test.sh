#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SCRIPT="$ROOT/hypr/randwall.sh"
TEST_TMP=$(mktemp -d)
trap 'rm -rf "$TEST_TMP"' EXIT

pass_count=0

fail() {
    printf 'not ok - %s\n' "$1" >&2
    exit 1
}

pass() {
    pass_count=$((pass_count + 1))
    printf 'ok %d - %s\n' "$pass_count" "$1"
}

setup_case() {
    CASE_DIR=$(mktemp -d "$TEST_TMP/case.XXXXXX")
    export AWWW_IMG_LOG="$CASE_DIR/images.log"
    export AWWW_DAEMON_LOG="$CASE_DIR/daemon.log"
    export AWWW_STATE_DIR="$CASE_DIR/state"
    mkdir -p "$AWWW_STATE_DIR" "$CASE_DIR/bin"

    cat > "$CASE_DIR/bin/awww" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in
    query)
        if [ ! -e "$AWWW_STATE_DIR/daemon" ]; then
            exit 1
        fi
        if [ -e "$AWWW_STATE_DIR/wallpaper-set" ]; then
            printf 'eDP-1: 1920x1080, scale: 1, currently displaying: image: /previous.jpg\n'
        fi
        ;;
    img)
        printf '%s\n' "${2:-}" >> "$AWWW_IMG_LOG"
        ;;
esac
EOF

    cat > "$CASE_DIR/bin/awww-daemon" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
touch "$AWWW_STATE_DIR/daemon"
printf 'started\n' >> "$AWWW_DAEMON_LOG"
EOF

    cat > "$CASE_DIR/bin/sleep" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF

    chmod +x "$CASE_DIR/bin/"*
    export PATH="$CASE_DIR/bin:$PATH"
    export WALL_DIR="$CASE_DIR/wallpapers"
    mkdir -p "$WALL_DIR"
    touch "$AWWW_STATE_DIR/daemon"
}

test_specific_file_with_spaces() {
    setup_case
    local wallpaper="$CASE_DIR/wallpapers/wall paper.jpg"
    touch "$wallpaper"
    bash "$SCRIPT" "$wallpaper"
    [ "$(< "$AWWW_IMG_LOG")" = "$wallpaper" ] || fail 'specific file with spaces is passed intact'
    pass 'specific file with spaces is passed intact'
}

test_random_ignores_non_images() {
    setup_case
    touch "$WALL_DIR/only-image.webp" "$WALL_DIR/notes.txt"
    bash "$SCRIPT"
    [ "$(< "$AWWW_IMG_LOG")" = "$WALL_DIR/only-image.webp" ] || fail 'random selection ignores non-images'
    pass 'random selection ignores non-images'
}

test_if_unset_preserves_existing_wallpaper() {
    setup_case
    touch "$AWWW_STATE_DIR/wallpaper-set" "$WALL_DIR/new.jpg"
    bash "$SCRIPT" --if-unset
    [ ! -e "$AWWW_IMG_LOG" ] || fail '--if-unset preserves an existing wallpaper'
    pass '--if-unset preserves an existing wallpaper'
}

test_if_unset_selects_when_no_wallpaper_exists() {
    setup_case
    touch "$WALL_DIR/first.jpg"
    bash "$SCRIPT" --if-unset
    [ "$(< "$AWWW_IMG_LOG")" = "$WALL_DIR/first.jpg" ] || fail '--if-unset selects a wallpaper when none exists'
    pass '--if-unset selects a wallpaper when none exists'
}

test_missing_file_is_rejected() {
    setup_case
    if bash "$SCRIPT" "$CASE_DIR/missing.jpg" >/dev/null 2>&1; then
        fail 'missing explicit wallpaper is rejected'
    fi
    [ ! -e "$AWWW_IMG_LOG" ] || fail 'missing explicit wallpaper is rejected'
    pass 'missing explicit wallpaper is rejected'
}

test_starts_daemon_as_fallback() {
    setup_case
    rm "$AWWW_STATE_DIR/daemon"
    touch "$WALL_DIR/fallback.jpg"
    bash "$SCRIPT"
    [ -e "$AWWW_DAEMON_LOG" ] || fail 'daemon is started when initially unavailable'
    [ "$(< "$AWWW_IMG_LOG")" = "$WALL_DIR/fallback.jpg" ] || fail 'daemon is started when initially unavailable'
    pass 'daemon is started when initially unavailable'
}

test_daemon_startup_failure_exits() {
    setup_case
    rm "$AWWW_STATE_DIR/daemon"
    cat > "$CASE_DIR/bin/awww-daemon" <<'EOF'
#!/usr/bin/env bash
exit 1
EOF
    chmod +x "$CASE_DIR/bin/awww-daemon"
    touch "$WALL_DIR/test.jpg"
    if bash "$SCRIPT" >/dev/null 2>&1; then
        fail 'script should exit non-zero when daemon fails to start'
    fi
    [ ! -e "$AWWW_IMG_LOG" ] || fail 'awww img must not be called when daemon fails'
    pass 'daemon startup failure propagates exit 1'
}

test_awww_img_failure_propagates() {
    setup_case
    cat > "$CASE_DIR/bin/awww" <<'EOF'
#!/usr/bin/env bash
case "${1:-}" in
    query)
        touch "$AWWW_STATE_DIR/daemon"
        printf 'eDP-1: image: /prev.jpg\n'
        ;;
    img)
        exit 42
        ;;
esac
EOF
    chmod +x "$CASE_DIR/bin/awww"
    touch "$WALL_DIR/test.jpg"
    bash "$SCRIPT" >/dev/null 2>&1 && exit_code=0 || exit_code=$?
    [ "$exit_code" -eq 42 ] || fail "awww img exit code (42) not propagated, got $exit_code"
    pass 'awww img failure exit code propagated'
}

test_specific_file_with_spaces
test_random_ignores_non_images
test_if_unset_preserves_existing_wallpaper
test_if_unset_selects_when_no_wallpaper_exists
test_missing_file_is_rejected
test_starts_daemon_as_fallback
test_daemon_startup_failure_exits
test_awww_img_failure_propagates