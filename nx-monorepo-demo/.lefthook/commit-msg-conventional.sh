#!/usr/bin/env bash
# Validasi Conventional Commits — shell murni (tanpa Node), untuk monorepo campuran.
set -euo pipefail
msg_file="${1:?path pesan commit tidak diberikan}"
subject="$(grep -vE '^\s*#' "$msg_file" | sed '/^\s*$/d' | head -n1 || true)"

case "$subject" in
  "Merge "*|"Revert "*|"fixup!"*|"squash!"*) exit 0 ;;
esac

types='feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert'
# scope opsional; contoh scope monorepo: feat(web):, fix(api):, chore(mobile):
if [[ ! "$subject" =~ ^(${types})(\([a-z0-9._-]+\))?(!)?:\ .{1,} ]]; then
  cat >&2 <<EOF
✗ Pesan commit tidak sesuai Conventional Commits.
  Diberikan : ${subject:-(kosong)}
  Format    : <type>(scope)!: deskripsi   → contoh: feat(web): tambah halaman login
  Type valid: ${types//|/, }
EOF
  exit 1
fi
(( ${#subject} <= 72 )) || { echo "✗ Subject > 72 char, ringkas." >&2; exit 1; }
