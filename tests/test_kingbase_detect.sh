#!/usr/bin/env bash
# Usage: tests/test_kingbase_detect.sh [path-to-kdu] [expected SYS_VERSION: 12|14]
set -u
bin="$(cd "$(dirname "${1:-./kdu}")" && pwd)/$(basename "${1:-./kdu}")"
ver="${2:-14}"
work="$(mktemp -d "${TMPDIR:-/tmp}/kdu-detect.XXXXXX")"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/run" "$work/kes/sys_wal" "$work/kes/base" "$work/kes/global" \
         "$work/pg/pg_wal" "$work/pg/base" "$work/pg/global" "$work/arch"
echo "$ver" > "$work/kes/SYS_VERSION"
touch "$work/kes/global/sys_control"
echo "$ver" > "$work/pg/PG_VERSION"
touch "$work/pg/global/pg_control"

run_case() { # $1=data dir
  printf 'KINGBASE_DATA=%s\nARCHIVE_DEST=%s\n' "$1" "$work/arch" > "$work/run/kdu.ini"
  (cd "$work/run" && timeout 5 "$bin" 'show;' 2>&1)
}
out="$(run_case "$work/kes")"; rc=$?
echo "$out" | grep -q "SYS_VERSION=$ver" || { echo "FAIL: Kingbase dir not accepted"; echo "$out"; exit 1; }
out="$(run_case "$work/pg")"
echo "$out" | grep -q "仅适配金仓" || { echo "FAIL: PostgreSQL dir not rejected"; echo "$out"; exit 1; }
other=12; [ "$ver" = 12 ] && other=14
echo "$other" > "$work/kes/SYS_VERSION"
out="$(run_case "$work/kes")"
echo "$out" | grep -q "不匹配" || { echo "FAIL: version mismatch not rejected"; echo "$out"; exit 1; }
echo "kingbase detect tests passed (SYS_VERSION=$ver)"
