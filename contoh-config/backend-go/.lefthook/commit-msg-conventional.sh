#!/usr/bin/env bash
# Validasi Conventional Commits — SHELL MURNI (tanpa Node/commitlint).
# Dipakai oleh hook commit-msg di lefthook.yml (repo Go).
#
# Format wajib:  <type>(<scope opsional>)!: <deskripsi>
#   contoh: feat(auth): tambah login   |  fix!: perbaiki race condition
set -euo pipefail

msg_file="${1:?path file pesan commit tidak diberikan}"
# Ambil baris pertama non-komentar (subject).
subject="$(grep -vE '^\s*#' "$msg_file" | sed '/^\s*$/d' | head -n1 || true)"

# Lewati commit khusus git (merge/revert/fixup) — bukan urusan aturan ini.
case "$subject" in
  "Merge "*|"Revert "*|"fixup!"*|"squash!"*) exit 0 ;;
esac

types='feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert'
pattern="^(${types})(\([a-z0-9._-]+\))?(!)?: .{1,}"

if [[ ! "$subject" =~ $pattern ]]; then
  cat >&2 <<EOF
✗ Pesan commit tidak sesuai Conventional Commits.

  Diberikan : ${subject:-(kosong)}
  Format    : <type>(scope opsional)!: deskripsi
  Type valid: ${types//|/, }

  Contoh    : feat(order): tambah endpoint checkout
              fix!: perbaiki deadlock pada worker
EOF
  exit 1
fi

# Batasi panjang subject (konvensi umum <= 72 char).
if (( ${#subject} > 72 )); then
  echo "✗ Subject terlalu panjang (${#subject} > 72 char). Ringkas." >&2
  exit 1
fi
