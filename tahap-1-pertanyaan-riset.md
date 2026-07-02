# Tahap 1 — Pertanyaan Riset & Kriteria Sukses

> Dokumentasi hasil **Tahap 1** dari R&D pemilihan git hooks manager.
> Mengacu ke kerangka di [kerangka-berpikir-rnd.md](kerangka-berpikir-rnd.md)
> dan keputusan di [tahap-0-analisis-kebutuhan.md](tahap-0-analisis-kebutuhan.md).
> Tanggal: 2026-07-01

---

## Tujuan tahap ini

Tahap 0 menyimpulkan **arah ke Lefthook** — tapi itu masih di atas kertas.
Tahap 1 mengubahnya jadi **pertanyaan yang bisa divonis benar/salah**, supaya PoC
punya target yang jelas dan kita tahu kapan bilang "terbukti" vs "gagal".

Prinsip: setiap pertanyaan harus punya **kriteria sukses yang bisa diukur/dibuktikan**,
bukan penilaian rasa ("kelihatannya lebih baik").

---

## Pertanyaan utama (hipotesis)

> **Apakah Lefthook bisa menjadi git hooks manager yang seragam untuk repo
> backend berbasis Go DAN repo frontend berbasis JS — tanpa memaksa runtime asing,
> dengan config yang bisa dirawat, dan tanpa mengganggu alur kerja developer?**

Pertanyaan besar ini dipecah jadi sub-pertanyaan yang masing-masing bisa diuji.

---

## Scope hook yang dikunci (dikonfirmasi)

Agar PoC tidak melebar, hook yang diuji dikunci sebagai berikut:

| Repo | `pre-commit` | `pre-push` |
|------|--------------|------------|
| **Backend (Go)** | `gofmt` + `go vet` (file `*.go` staged) | `go test ./...` |
| **Frontend (JS)** | lint + format pada file staged: `eslint`/`prettier` via `{staged_files}` bawaan Lefthook (**menggantikan** tool lint-staged, bukan memakainya) | `pnpm syncpack list-mismatches` (replikasi Husky lama) |

Hook lain (mis. commit-msg lint, secret scanning) **di luar scope PoC** — bisa
ditambah setelah konsep terbukti.

## Sub-pertanyaan & kriteria sukses

### Q1 — Kompatibilitas BE (Go), tanpa Node
**Pertanyaan:** Bisakah Lefthook menjalankan tooling Go standar sebagai hooks,
tanpa memasang Node sama sekali?

- **Uji:** pasang Lefthook di repo backend Go, set `pre-commit` → `gofmt` + `go vet`
  (+ `golangci-lint` bila ada), `pre-push` → `go test ./...`.
- **✅ Sukses bila:**
  - Lefthook terpasang & hooks aktif **tanpa** `package.json`/Node di repo.
  - Commit dengan kode belum ter-`gofmt` → **diblokir**.
  - Commit dengan kode bersih → **lolos**.
  - Push dengan test gagal → **diblokir**.
- **❌ Gagal bila:** butuh Node untuk instalasi/eksekusi, atau hook tidak memblokir
  pelanggaran.

### Q2 — Migrasi FE (JS) dari Husky, perilaku identik
**Pertanyaan:** Bisakah hook Husky yang sudah berjalan di repo frontend JS dipindah
ke Lefthook dengan perilaku sama, dan Husky dicopot bersih?

- **Uji:** pindahkan `.husky/pre-push` (`pnpm syncpack list-mismatches`) ke
  `lefthook.yml`; hapus `husky` dari `devDependencies`; hapus folder `.husky/`.
- **✅ Sukses bila:**
  - `pre-push` tetap menjalankan `pnpm syncpack list-mismatches` dengan hasil sama.
  - Tidak ada sisa Husky (`prepare: husky`, folder `.husky/`, devDep `husky`).
  - Hooks aktif untuk anggota tim FE setelah setup standar.
- **❌ Gagal bila:** perilaku berubah, atau ada sisa konfigurasi Husky yang bentrok.

### Q3 — Keseragaman & kemudahan rawat
**Pertanyaan:** Apakah pola config Lefthook konsisten antar kedua repo, sehingga
seragam dan mudah dipahami?

- **Uji:** bandingkan `lefthook.yml` BE dan FE.
- **✅ Sukses bila:**
  - Struktur file sama (hanya perintah yang beda per-stack).
  - Anggota tim yang belum pernah lihat bisa membaca & paham fungsinya
    tanpa penjelasan panjang.
- **❌ Gagal bila:** tiap repo butuh trik/konfigurasi khusus yang tidak seragam.

### Q4 — Pengalaman fresh-clone (auto-install)
**Pertanyaan:** Setelah clone, apakah hooks aktif tanpa langkah manual per-hook?

- **Uji:** clone bersih → jalankan langkah setup yang didokumentasikan → commit.
- **✅ Sukses bila:** hooks aktif otomatis setelah **satu** langkah setup
  (`lefthook install`, atau via `postinstall`/Makefile), bukan copy file manual.
- **❌ Gagal bila:** tiap developer harus memasang hook secara manual satu per satu.

### Q5 — Tidak mengganggu alur kerja (DX & performa)
**Pertanyaan:** Apakah hooks cukup cepat dan tidak menghambat, serta ada jalan
darurat saat perlu?

- **Uji:** ukur waktu `pre-commit` pada perubahan tipikal (beberapa file); coba skip.
- **✅ Sukses bila:**
  - `pre-commit` pada perubahan tipikal **≤ ~5 detik** (angka nyata dicatat, bukan kira-kira).
  - Tersedia cara skip darurat yang terdokumentasi (`LEFTHOOK=0 ...` atau `git ... --no-verify`).
- **❌ Gagal bila:** pre-commit terasa lambat mengganggu, atau tidak ada jalan skip.

### Q6 — Cross-platform (kondisional) → **N/A (SUDAH DITUTUP)**
**Pertanyaan:** Jika ada developer Windows, apakah Lefthook berjalan di sana?

- **Status:** ⚪ **N/A.** Dikonfirmasi seluruh developer memakai **mac/Linux**, tidak
  ada Windows. Q6 tidak berlaku dan **tidak diuji** di PoC — hemat waktu pada hal
  yang tak relevan.
- *(Bila komposisi tim berubah dan ada developer Windows di kemudian hari, aktifkan
  kembali Q6: verifikasi instalasi & eksekusi hook di 1 mesin Windows.)*

---

## Ambang "terbukti" secara keseluruhan

Hipotesis utama dianggap **TERBUKTI** bila:

- **Q1, Q2, Q3, Q4 semuanya ✅** (ini inti: jalan di dua stack, seragam, auto-install), **dan**
- **Q5 ✅** (tidak mengganggu), **dan**
- **Q6 ✅ atau N/A**.

Bila ada sub-pertanyaan yang ❌ → belum tentu batal; catat sebagai temuan dan bawa
ke Tahap 2 (kriteria tolak) untuk menilai apakah itu *deal-breaker* atau sekadar
catatan kecil.

---

## Yang SENGAJA tidak diuji di sini (batas scope)

- Perbandingan kecepatan Lefthook vs Husky head-to-head → tidak relevan; Husky sudah
  gugur di Tahap 0. Kita hanya perlu membuktikan Lefthook **cukup baik**, bukan
  "lebih cepat dari Husky".
- Fitur Lefthook yang tidak kita butuhkan (mis. integrasi tertentu) → di luar scope.

---

## Langkah berikutnya

- **Tahap 2** — tuliskan **kriteria tolak** (apa yang membuat kita membatalkan Lefthook
  walau Tahap 0 sudah condong ke sana), lalu
- **Tahap 4 (PoC)** — jawab Q1–Q6 dengan bukti nyata; serang yang paling berisiko dulu
  (kandidat: Q4 auto-install lintas repo & Q2 migrasi FE tanpa sisa).
