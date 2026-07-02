# Config Lefthook — Tingkat Expert

Config ini bukan sekadar "berfungsi", tapi mencerminkan keputusan sadar atas *tradeoff*.
Kedua `lefthook.yml` sudah **divalidasi** (`lefthook validate` → *All good*).

## Isi

```
contoh-config/
├── backend-go/
│   ├── lefthook.yml                 # config Go (tanpa Node)
│   ├── .lefthook/commit-msg-conventional.sh   # validasi commit msg, shell murni
│   └── Makefile.snippet             # auto-install via `make setup`
├── frontend-js/
│   ├── lefthook.yml                 # config JS (eslint/prettier/commitlint/syncpack)
│   └── package.json.snippet         # migrasi Husky -> Lefthook
├── lefthook-local.yml.example       # override per-developer (git-ignored)
└── shared-remote.yml.example        # aturan bersama lintas repo (remotes/extends)
```

## Keputusan expert & alasannya

| Keputusan | Kenapa (tradeoff) |
|-----------|-------------------|
| **pre-commit ringan, pre-push berat** | Commit sering → harus cepat (fmt/lint file staged). Test/lint penuh/vuln-scan mahal → cukup sebelum push. Menjaga DX tanpa mengorbankan kualitas. |
| **`skip` saat merge/rebase** | Saat merge/rebase, "staged files" tidak merepresentasikan niat developer → hook malah mengganggu. |
| **`skip` saat `$CI` terisi** | CI punya pipeline sendiri. Menjalankan hook lagi di CI = duplikasi & lambat. (Menjawab item "hooks vs CI".) |
| **Go: commit-msg pakai shell, BUKAN commitlint** | commitlint = tool Node. Memakainya di repo Go **melanggar batasan mati** (tanpa Node). Shell menjaga konsistensi prinsip. |
| **`stage_fixed: true`** | Formatter memperbaiki file lalu otomatis `git add` — menggantikan lint-staged, tanpa langkah manual. |
| **grup `format` `piped`** | gofmt lalu goimports harus berurutan (menghindari saling menimpa); sisanya paralel. |
| **`min_version` + `assert_lefthook_installed`** | Cegah "beda di mesinku" & hook yang diam-diam tidak aktif. |
| **`tags` per job** | Bisa jalankan/skip selektif: `LEFTHOOK_EXCLUDE=security git push`. |
| **`fail_text`** | Pesan gagal langsung memberi tahu cara memperbaiki — bukan sekadar exit 1. |
| **`output` diringkas** | Tampilkan meta/summary/failure; sembunyikan noise saat sukses. |
| **`lefthook-local.yml`** | Developer bisa override lokal (mis. skip job yang tool-nya belum ada) tanpa mengubah config tim. |
| **`remotes`/`extends`** | Satu sumber kebenaran aturan lintas repo — ganti versi sekali, semua repo ikut. |

## Cara pakai

**Backend (Go):**
```bash
brew install lefthook          # tanpa Node
# salin lefthook.yml + folder .lefthook/ ke root repo, tambah target Makefile
make setup
```

**Frontend (JS):**
```bash
# salin lefthook.yml, terapkan perubahan package.json.snippet
pnpm install                   # 'prepare' -> lefthook install otomatis
```

## Catatan

Job mengandaikan tool terpasang: `goimports`, `golangci-lint`, `govulncheck` (Go);
`eslint`, `prettier`, `commitlint`, `syncpack`, `tsc`, test runner (JS). Yang belum
dibutuhkan tinggal dihapus/di-skip. `fail_text` sudah memberi petunjuk instalasi.
