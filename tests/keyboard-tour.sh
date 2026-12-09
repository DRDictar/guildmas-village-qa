#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
session="guildmas-keyboard-$(agent-browser session id --scope worktree --prefix qa)-$$"
browser() { agent-browser --session "$session" "$@"; }
trap 'browser close >/dev/null 2>&1 || :' EXIT

press() { browser press "$1" >/dev/null; }
expect_stop() {
    expected=$1
    state=$(browser eval '[location.hash, document.activeElement.id].join(" ")')
    state=${state#\"}
    state=${state%\"}
    if [ "$state" != "#$expected $expected" ]; then
        printf 'FAIL: expected URL #%s and focus %s; observed %s\n' \
            "$expected" "$expected" "$state" >&2
        exit 1
    fi
    printf 'PASS: URL #%s and focus %s\n' "$expected" "$expected"
}

browser open "file://$root/index.html" >/dev/null
press Tab
press Enter
expect_stop frosting

for stop in cookies labels map; do
    press Tab
    press Tab
    press Enter
    expect_stop "$stop"
done
