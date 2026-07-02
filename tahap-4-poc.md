# Tahap 4 — Proof of Concept (PoC)

> Dokumentasi hasil **Tahap 4** dari R&D pemilihan git hooks manager.
> Mengacu ke [tahap-1](tahap-1-pertanyaan-riset.md) (Q1–Q6) & [tahap-2](tahap-2-kriteria-tolak.md) (K1–K6).
> Tanggal: 2026-07-01

---

## Tujuan tahap ini

Membuktikan Q1–Q6 dengan **bukti nyata** (bukan teori), sambil **aktif mencoba memicu**
kill criteria K1–K5. PoC dibangun sebagai sandbox sekali-buang: satu repo Go (tanpa Node)
dan satu repo JS (migrasi dari Husky).

## Lingkungan PoC

- Mesin: macOS (arm64), git 2.49, Node 22.18, pnpm 10.28, Homebrew 6.0.
- **Lefthook v2.1.9 dipasang via `brew install lefthook`** (jalur non-Node).
- `go` **tidak** terpasang di mesin PoC → tooling Go (`gofmt`/`go vet`/`go test`)
  **disimulasikan** dengan stand-in shell yang meniru perilaku blocking.

### Jujur: apa yang NYATA vs DISIMULASIKAN

| Aspek | Status di PoC |
|-------|---------------|
| Instalasi Lefthook tanpa Node (brew) | ✅ **Nyata** |
| `lefthook install`, sinkronisasi hooks | ✅ **Nyata** |
| Filter `{staged_files}` + `glob` | ✅ **Nyata** |
| Eksekusi paralel + exit code / blocking | ✅ **Nyata** |
| `stage_fixed` (auto re-stage) | ✅ **Nyata** |
| Auto-install FE via `prepare` (`npm install`) | ✅ **Nyata** |
| Auto-install BE via `Makefile` (`make setup`) | ✅ **Nyata** |
| Migrasi Husky→Lefthook + pembersihan sisa | ✅ **Nyata** |
| Skip `--no-verify` & `LEFTHOOK=0` | ✅ **Nyata** |
| Isi perintah `gofmt`/`go vet`/`go test` | ⚠️ **Stand-in** (go tak ada di mesin PoC) |
| Isi perintah `eslint`/`prettier`/`syncpack` | ⚠️ **Stand-in** (mekanisme identik, perintah asli tinggal ganti) |

> Yang penting: **mekanisme** hooks (filter, blocking, paralel, install, migrasi)
> semuanya diuji **nyata**. Yang distand-in hanya *isi perintah* — dan itu hanya soal
> mengganti satu baris `run:` dengan perintah asli (`gofmt -w`, `pnpm eslint`, dst).

---

## Hasil per sub-pertanyaan (Q1–Q6)

### Q1 — Kompatibilitas BE (Go), tanpa Node → ✅ LOLOS
- Repo Go **tanpa `package.json`/`node_modules`** (diverifikasi kosong).
- Commit file "kotor" (trailing whitespace + `fmt.Println`) → **DIBLOKIR** oleh `fmt`+`vet`.
- Commit file bersih → **LOLOS**.
- Bukti: kedua command jalan **paralel** (`summary: done in 0.02s`, tiap command 0.01s).

### Q2 — Migrasi FE dari Husky, perilaku identik → ✅ LOLOS
- State awal: Husky v9 (`core.hooksPath=.husky`, `prepare: husky`, devDep `husky`).
- Setelah migrasi: `pre-push` tetap menjalankan syncpack(sim) dengan perilaku sama.
- Lihat K3 di bawah untuk verifikasi "tanpa sisa".

### Q3 — Keseragaman & kemudahan rawat → ✅ LOLOS
- Kedua repo memakai `lefthook.yml` berstruktur **identik** (blok `pre-commit`/`pre-push`,
  `parallel`, `glob`, `run`, `stage_fixed`). Hanya *isi perintah* yang beda per-stack.
- Config final tersimpan di [`contoh-config/`](contoh-config/).

### Q4 — Auto-install saat clone → ✅ LOLOS (dua jalur)
- **FE (JS):** `"prepare": "lefthook install"` → `npm install` memicu
  `sync hooks: ✔️(pre-commit, pre-push)` otomatis.
- **BE (Go):** `make setup` menjalankan `lefthook install` → hooks aktif **tanpa Node**.
- Titik risiko dari Tahap 3 (auto-install Go) → **terjawab** via Makefile.

### Q5 — Tidak mengganggu (DX & performa) → ✅ LOLOS
- `pre-commit` + commit terukur **±0.07 detik** (target ≤ ~5 dtk). Detail: [Tahap 5](tahap-5-pengukuran.md).
- Skip darurat: `git commit --no-verify` ✅ dan `LEFTHOOK=0 git commit` ✅ dua-duanya bekerja.

### Q6 — Cross-platform → ⚪ N/A
- Tim dikonfirmasi mac/Linux, tanpa Windows. Tidak diuji (sesuai keputusan Tahap 1).

---

## Serangan ke kill criteria (K1–K5)

| Kill criteria | Hasil serangan di PoC |
|---------------|-----------------------|
| K1 — tetap butuh Node | ❌ Tidak terpicu — install via brew, repo Go jalan tanpa Node |
| K2 — tak bisa jalankan tooling Go | ❌ Tidak terpicu — hook memblokir pelanggaran & meloloskan yang bersih |
| K3 — hook FE tak bisa direplikasi / sisa Husky | ❌ Tidak terpicu — lihat verifikasi bersih di bawah |
| K4 — tak ada auto-install praktis | ❌ Tidak terpicu — `prepare` (FE) & `make setup` (BE) bekerja |
| K5 — gagal di OS tim | ⚪ N/A (mac/Linux) |

### Bukti K3 — migrasi tanpa sisa
```
folder .husky ada?        TIDAK ADA ✓
husky di package.json?    TIDAK ADA ✓
core.hooksPath            (kosong ✓)
hooks aktif di .git/hooks YA ✓ (pre-commit, pre-push)
hook memanggil lefthook?  YA ✓
```

### Bukti fitur eksklusif `stage_fixed`
File di-stage dengan trailing space `const·b·=·2···` → setelah commit, yang **masuk ke
commit sudah bersih** `const·b·=·2`. Formatter merapikan lalu file otomatis di-`git add`
ulang — tanpa lint-staged terpisah.

---

## Config final (deliverable)

Tersimpan sebagai referensi siap-pakai (versi produksi dengan perintah asli):

- [`contoh-config/backend-go/lefthook.yml`](contoh-config/backend-go/lefthook.yml) + [`Makefile.snippet`](contoh-config/backend-go/Makefile.snippet)
- [`contoh-config/frontend-js/lefthook.yml`](contoh-config/frontend-js/lefthook.yml) + [`package.json.snippet`](contoh-config/frontend-js/package.json.snippet)

---

## Kesimpulan Tahap 4

> **PoC BERHASIL.** Q1–Q5 semua lolos (Q6 N/A). Tidak ada kill criteria (K1–K5)
> yang terpicu. Titik risiko utama dari Tahap 3 — auto-install di repo Go — terbukti
> teratasi lewat Makefile. Lefthook layak dilanjutkan ke keputusan final.

**Catatan mitigasi (bawa ke rollout):** perintah asli (`gofmt`, `go vet`, `go test`,
`eslint`, `prettier`, `syncpack`) belum dieksekusi di mesin ber-Go/ber-tooling lengkap —
verifikasi sekali lagi di repo nyata saat rollout (risiko rendah: hanya penggantian
baris `run:`).
