# R&D — Git Hooks Manager: Lefthook

**Status:** Usulan keputusan (siap disetujui) · **Tanggal:** 2026-07 · **Cakupan:** Frontend (JS) + Backend (Go)

> **Kesimpulan:** kami mengadopsi **Lefthook** sebagai git hooks manager standar — satu tool
> seragam yang berjalan di Go tanpa memaksa Node, dan tetap mulus untuk frontend JS.

Dokumen ini punya dua bagian: **A. Kenapa** (untuk stakeholder) dan **B. Cara Pakai** (untuk engineer).

**Contoh code (GitHub):** https://github.com/dery-konnco/lefthook-rnd
- Monorepo web + mobile (JS): https://github.com/dery-konnco/lefthook-rnd/tree/main/nx-monorepo-demo
- Service Go (repo terpisah): https://github.com/dery-konnco/lefthook-rnd/tree/main/go-service-demo
- Config siap-pakai: https://github.com/dery-konnco/lefthook-rnd/tree/main/contoh-config

---
---

# BAGIAN A — Kenapa Lefthook

## 1. Ringkasan Eksekutif (TL;DR)

- **Rekomendasi:** adopsi **Lefthook** sebagai git hooks manager standar untuk seluruh tim
  (frontend & backend).
- **Alasan inti:** kita butuh **satu tool yang seragam** untuk tim Frontend (JS) dan Backend (Go).
  Husky **wajib Node** — memaksanya masuk ke project Go yang tidak memakai Node. Lefthook berjalan
  tanpa runtime asing, sehingga cocok untuk kedua stack.
- **Biaya:** kecil dan sekali bayar (migrasi 1 hook di FE; backend dari nol). **Risiko:** rendah,
  dan **mudah dibatalkan** bila perlu.
- **Bukti:** sudah divalidasi lewat proof-of-concept nyata (bagian 6).

**Keputusan yang diminta:** persetujuan untuk menerapkan Lefthook di repo frontend dan backend.

## 2. Masalah & Konteks

Git hooks (pengecekan otomatis sebelum commit/push, mis. format & lint) menjaga kualitas kode
konsisten. Masalahnya, hooks bawaan git tidak ikut ter-*version* sehingga tidak konsisten antar
developer. Kita perlu tool yang membuat hooks **terstandar, ter-commit, dan auto-install**.

| Tim | Stack | Kondisi saat ini |
|-----|-------|------------------|
| Frontend | JavaScript/TypeScript (Node, monorepo) | Sudah memakai **Husky** |
| Backend | **Go** (tidak memakai Node) | Belum ada hooks manager |

Tujuan: **satu jenis tool yang sama** dipakai kedua tim, agar aturan & cara kerja seragam.

## 3. Batasan Utama (penentu keputusan)

> **Project Go tidak membutuhkan Node.** Memasang Husky di repo Go berarti memaksa install Node
> hanya demi git hooks — ketergantungan yang tidak perlu. Tool apa pun yang mewajibkan Node
> otomatis tidak cocok untuk backend.

## 4. Opsi yang Dipertimbangkan

| Opsi | Keputusan | Alasan |
|------|-----------|--------|
| **Husky** (dipakai semua) | Ditolak | Wajib Node → melanggar batasan backend Go |
| **pre-commit** (pre-commit.com) | Ditolak | Bebas Node tapi wajib **Python** — hanya memindah ketergantungan |
| **simple-git-hooks** | Ditolak | Berbasis Node, gugur alasan sama dengan Husky |
| **Git hooks native / tanpa tool** | Ditolak | Tidak ter-version, kehilangan auto-install & fitur penting |
| **Lefthook** | **Dipilih** | Binary mandiri tanpa runtime asing; jalan di Go & JS; config terpusat |

## 5. Perbandingan Husky vs Lefthook

| Aspek | Husky | Lefthook |
|-------|-------|----------|
| Ketergantungan | Wajib Node/npm | Binary mandiri (tanpa Node) |
| Dukungan bahasa | JS-sentris | Lintas bahasa (Go, JS, dll) |
| Cocok untuk backend Go | Tidak | Ya |
| Menyeragamkan lintas tim | Sulit | Bisa (satu tool untuk FE+BE) |
| Eksekusi paralel | Tidak (berurutan) | Ya (bawaan) |
| Filter file yang diubah | Perlu tool tambahan (lint-staged) | Bawaan |
| Konfigurasi | Tersebar | Terpusat (satu file) |
| Popularitas/ekosistem | Lebih besar | Lebih kecil (tapi stabil & terawat) |
| Biaya pindah bagi FE | — (sudah dipakai) | Migrasi 1 hook |

**Cara membaca:** Husky unggul hanya di sisi "kenyamanan ekosistem" (popularitas). Lefthook unggul
di semua hal yang **menentukan tujuan kita** — terutama bisa dipakai backend Go tanpa Node dan
menyeragamkan kedua tim. Karena tujuannya keseragaman lintas stack, Lefthook menang.

## 6. Bukti (Proof of Concept)

Sudah diuji langsung, bukan sekadar teori:

- **Instalasi tanpa Node** di lingkungan Go — berhasil.
- **Migrasi Husky → Lefthook** di frontend — bersih, tanpa sisa konfigurasi lama.
- **Auto-install saat setup** — frontend otomatis via package manager; backend via satu perintah.
- **Pengecekan memblokir kode bermasalah** dan meloloskan kode bersih — sesuai harapan.
- **Kecepatan** — pengecekan pre-commit sangat cepat (di bawah 0,1 detik pada skala uji).
- **Kesehatan proyek** — aktif dirilis, lisensi MIT (aman untuk penggunaan komersial).

Diperagakan pada **monorepo frontend (web + mobile)** dan **repo backend Go terpisah** — keduanya
dikelola satu jenis tool yang sama.

## 7. Biaya, Risiko & Mitigasi

| Hal | Penilaian | Mitigasi |
|-----|-----------|----------|
| Biaya migrasi FE | Kecil (1 hook + 1 baris config) | Terbukti mulus di PoC |
| Backend | Nol migrasi (pasang dari nol) | — |
| Kurva belajar (format YAML) | Rendah | Template config seragam |
| Ekosistem lebih kecil dari Husky | Rendah | Dokumentasi resmi baik; config stabil |
| Salah pilih di kemudian hari | **Mudah dibalik** | Ganti git hooks = keputusan murah dibalik |

**Kesimpulan risiko:** rendah menyeluruh, dan reversible.

## 8. Keputusan & Rencana Penerapan

**Keputusan:** adopsi Lefthook untuk frontend dan backend.

1. **Backend (Go):** pasang Lefthook dari nol (Homebrew/binary, tanpa Node) + setup otomatis.
2. **Frontend (JS):** migrasi dari Husky ke Lefthook (config setara, hapus Husky).
3. **Pantau 2–4 minggu.** Bila ada kendala tak terduga, kembalikan ke kondisi semula (murah & cepat).

---
---

# BAGIAN B — Cara Pakai (Engineer)

## 9. Prasyarat — pasang Lefthook (sekali per mesin)

Tim Go pakai brew/binary (tanpa Node). Tim JS boleh brew atau via npm.

```bash
# macOS / Linux (disarankan untuk semua, termasuk Go)
brew install lefthook

# via Go toolchain
go install github.com/evilmartians/lefthook@latest

# via npm/pnpm (khusus repo JS, opsional)
pnpm add -D lefthook
```

Cek: `lefthook version`

## 10. Setup di repo Frontend (JS / monorepo)

**Sekali saat migrasi (oleh 1 orang):**

1. Tambahkan `lefthook.yml` di root repo.
2. Ubah `package.json`:
   ```json
   {
     "scripts": {
       "prepare": "lefthook install"
     }
   }
   ```
3. Hapus jejak Husky:
   ```bash
   rm -rf .husky
   git config --unset core.hooksPath
   # hapus "husky" dari devDependencies
   ```
4. Commit.

**Tiap developer (otomatis):**
```bash
pnpm install     # script "prepare" otomatis menjalankan `lefthook install`
```

## 11. Setup di repo Backend (Go)

**Sekali saat setup (oleh 1 orang):** tambahkan `lefthook.yml` + target Makefile:
```makefile
.PHONY: setup
setup:
	lefthook install
	chmod +x .lefthook/*.sh
```

**Tiap developer (sekali setelah clone):**
```bash
make setup       # menjalankan `lefthook install` — tanpa Node
```

## 12. Cara Kerja Sehari-hari

Setelah terpasang, hooks jalan **otomatis**:

| Kapan | Yang terjadi |
|-------|--------------|
| `git commit` | **pre-commit**: format & lint file yang di-stage. File diperbaiki otomatis lalu di-stage ulang. Ada error → commit **diblokir**. |
| Menulis pesan commit | **commit-msg**: pesan divalidasi (Conventional Commits). Format salah → ditolak. |
| `git push` | **pre-push**: cek berat (test, type-check, lint penuh). Gagal → push diblokir. |

Contoh pesan commit yang benar:
```
feat(web): tambah halaman login
fix(api): perbaiki race condition
chore: update dependency
```

Kamu tidak perlu menjalankan apa pun manual — cukup `git commit` / `git push` seperti biasa.

## 13. Perintah Penting & Skip Darurat

```bash
lefthook run pre-commit            # jalankan hook manual (tes tanpa commit)
lefthook run pre-commit --jobs lint  # jalankan job tertentu saja
lefthook install                   # pasang hooks
lefthook uninstall                 # lepas hooks
lefthook validate                  # cek config valid
```

Melewati hook (darurat saja):
```bash
git commit -m "wip" --no-verify        # lewati pre-commit & commit-msg
git push --no-verify                   # lewati pre-push
LEFTHOOK=0 git commit -m "wip"         # cara lain
LEFTHOOK_EXCLUDE=security git push     # lewati job bertag 'security' saja
```

## 14. Mengubah / Menambah Hook

Semua diatur di `lefthook.yml`. Contoh:

```yaml
pre-commit:
  parallel: true
  jobs:
    - name: lint
      glob: "*.{ts,tsx}"                 # hanya untuk file ini
      run: pnpm eslint --fix {staged_files}
      stage_fixed: true                  # otomatis git-add hasil perbaikan
```

Prinsip: **pre-commit** = cepat & hanya file staged (format, lint ringan); **pre-push** = berat
(test penuh, type-check, lint seluruh project). Setelah mengubah, jalankan `lefthook validate`.

## 15. Troubleshooting

| Gejala | Sebab & solusi |
|--------|----------------|
| Hook tidak jalan | Belum `lefthook install`. FE: `pnpm install`. BE: `make setup`. |
| `lefthook: command not found` | Belum terpasang → `brew install lefthook`. |
| Commit ditolak "Conventional Commits" | Pakai format `type(scope): deskripsi`, mis. `fix(api): ...`. |
| Hook lama Husky masih muncul | `rm -rf .husky && git config --unset core.hooksPath`. |
| pre-commit lambat | Pindahkan tugas berat ke pre-push; pakai `{staged_files}` + `parallel: true`. |
| Ingin lihat yang dijalankan | `lefthook run pre-commit` (manual). |
