# Cara Pakai Lefthook (Panduan Engineer)

Panduan praktis memasang & memakai Lefthook di repo **Frontend (JS/NX monorepo)** dan
**Backend (Go)**. Untuk latar belakang "kenapa Lefthook", lihat dokumen keputusan terpisah.

---

## 1. Prasyarat — pasang Lefthook (sekali per mesin)

Pilih salah satu. **Tim Go pakai brew/binary (tanpa Node).** Tim JS boleh brew atau via npm.

```bash
# macOS / Linux (disarankan untuk semua, termasuk Go)
brew install lefthook

# via Go toolchain
go install github.com/evilmartians/lefthook@latest

# via npm/pnpm (khusus repo JS, opsional)
pnpm add -D lefthook
```

Cek: `lefthook version`

---

## 2. Setup di repo Frontend (JS / NX monorepo)

**Sekali saat migrasi (oleh 1 orang):**

1. Tambahkan `lefthook.yml` di root repo (lihat contoh config tim).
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
4. Commit perubahannya.

**Untuk tiap developer (otomatis):**
```bash
pnpm install     # script "prepare" otomatis menjalankan `lefthook install`
```
Hooks langsung aktif. Tidak ada langkah manual per-hook.

---

## 3. Setup di repo Backend (Go)

**Sekali saat setup (oleh 1 orang):**

1. Tambahkan `lefthook.yml` di root repo.
2. Tambahkan target ke `Makefile`:
   ```makefile
   .PHONY: setup
   setup:
   	lefthook install
   	chmod +x .lefthook/*.sh
   ```
3. Commit.

**Untuk tiap developer (sekali setelah clone):**
```bash
make setup       # menjalankan `lefthook install` — tanpa Node
```

> Catatan: repo Go **tidak** memakai `prepare`/npm. Auto-install lewat `make setup`.

---

## 4. Cara kerja sehari-hari

Setelah terpasang, hooks jalan **otomatis**:

| Kapan | Yang terjadi |
|-------|--------------|
| `git commit` | **pre-commit**: format & lint file yang di-stage. File diperbaiki otomatis lalu di-stage ulang. Kalau ada error → commit **diblokir**. |
| Menulis pesan commit | **commit-msg**: pesan divalidasi (Conventional Commits). Format salah → ditolak. |
| `git push` | **pre-push**: cek berat (test, type-check, lint penuh). Gagal → push diblokir. |

Contoh pesan commit yang benar:
```
feat(web): tambah halaman login
fix(api): perbaiki race condition
chore: update dependency
```

Kamu tidak perlu menjalankan apa pun manual — cukup `git commit` / `git push` seperti biasa.

---

## 5. Perintah yang sering dipakai

```bash
# Jalankan hook secara manual (tanpa commit) — berguna untuk mengetes
lefthook run pre-commit

# Jalankan hanya job tertentu
lefthook run pre-commit --jobs lint

# Pasang / lepas hooks
lefthook install
lefthook uninstall

# Cek config valid
lefthook validate
```

### Melewati hook (darurat saja)
```bash
git commit -m "wip" --no-verify        # lewati pre-commit & commit-msg
git push --no-verify                   # lewati pre-push
LEFTHOOK=0 git commit -m "wip"         # cara lain
LEFTHOOK_EXCLUDE=security git push     # lewati job bertag 'security' saja
```
> Gunakan seperlunya. Hook ada untuk melindungi, bukan mengganggu.

---

## 6. Mengubah / menambah hook

Semua diatur di `lefthook.yml`. Contoh menambah pengecekan:

```yaml
pre-commit:
  parallel: true
  jobs:
    - name: lint
      glob: "*.{ts,tsx}"                 # hanya untuk file ini
      run: pnpm eslint --fix {staged_files}
      stage_fixed: true                  # otomatis git-add hasil perbaikan
```

Prinsip penempatan:
- **pre-commit** → cepat, hanya file yang di-*stage* (format, lint ringan).
- **pre-push** → berat (test penuh, type-check, lint seluruh project).

Setelah mengubah config, jalankan `lefthook validate` untuk memastikan sah.

---

## 7. Override pribadi (opsional)

Butuh menyesuaikan di mesinmu sendiri tanpa mengganggu tim? Buat `lefthook-local.yml`
(tambahkan ke `.gitignore`):

```yaml
pre-push:
  jobs:
    - name: govulncheck      # skip job yang tool-nya belum kamu pasang
      skip: true
```

---

## 8. Troubleshooting

| Gejala | Sebab & solusi |
|--------|----------------|
| Hook tidak jalan sama sekali | Belum `lefthook install`. FE: `pnpm install`. BE: `make setup`. |
| `lefthook: command not found` | Belum terpasang di mesin → `brew install lefthook`. |
| Commit ditolak "Conventional Commits" | Pakai format `type(scope): deskripsi`, mis. `fix(api): ...`. |
| Hook lama Husky masih muncul | Sisa Husky: `rm -rf .husky && git config --unset core.hooksPath`. |
| pre-commit terasa lambat | Pindahkan tugas berat ke pre-push; pastikan pakai `{staged_files}` + `parallel: true`. |
| Ingin lihat apa yang dijalankan | `lefthook run pre-commit` (manual, verbose). |

---

## Ringkas

- Pasang sekali: `brew install lefthook`.
- FE: `pnpm install` (auto via `prepare`). · BE: `make setup`.
- Sehari-hari: `git commit` / `git push` seperti biasa — hooks jalan sendiri.
- Darurat: `--no-verify`.
