# Pemilihan Git Hooks Manager: Lefthook

**Status:** Usulan keputusan (siap disetujui) · **Tanggal:** 2026-07 · **Konteks:** Engineering (Frontend + Backend)

> Dokumen ini diformat untuk wiki (Confluence/Notion). Ringkasan di atas, detail di bawah.

---

## 1. Ringkasan Eksekutif (TL;DR)

- **Rekomendasi:** adopsi **Lefthook** sebagai git hooks manager standar untuk seluruh tim
  (frontend & backend).
- **Alasan inti:** kita butuh **satu tool yang seragam** untuk tim Frontend (JS) dan Backend (Go).
  Husky **wajib Node** — memaksanya masuk ke project Go yang tidak memakai Node. Lefthook
  berjalan tanpa runtime asing, sehingga cocok untuk kedua stack.
- **Biaya:** kecil dan sekali bayar (migrasi 1 hook di FE; backend dari nol). **Risiko:** rendah,
  dan **mudah dibatalkan** bila perlu.
- **Bukti:** sudah divalidasi lewat proof-of-concept nyata (lihat bagian 6).

**Keputusan yang diminta:** persetujuan untuk menerapkan Lefthook di repo frontend dan backend.

---

## 2. Masalah & Konteks

Git hooks (pengecekan otomatis sebelum commit/push, mis. format & lint) memastikan kualitas
kode konsisten. Masalahnya, hooks bawaan git tidak ikut ter-*version* sehingga tidak konsisten
antar developer. Kita perlu tool yang membuat hooks **terstandar, ter-commit, dan auto-install**.

Situasi tim:

| Tim | Stack | Kondisi saat ini |
|-----|-------|------------------|
| Frontend | JavaScript/TypeScript (Node, monorepo) | Sudah memakai **Husky** |
| Backend | **Go** (tidak memakai Node) | Belum ada hooks manager |

Tujuan: **satu jenis tool yang sama** dipakai kedua tim, agar aturan & cara kerja seragam.

---

## 3. Batasan Utama (penentu keputusan)

> **Project Go tidak membutuhkan Node.** Memasang Husky di repo Go berarti memaksa install
> Node hanya demi git hooks — ketergantungan yang tidak perlu dan tidak diinginkan.

Batasan ini yang paling menentukan: tool apa pun yang mewajibkan Node otomatis tidak cocok
untuk sisi backend.

---

## 4. Opsi yang Dipertimbangkan

| Opsi | Keputusan | Alasan |
|------|-----------|--------|
| **Husky** (dipakai semua) | Ditolak | Wajib Node → melanggar batasan backend Go |
| **pre-commit** (pre-commit.com) | Ditolak | Bebas Node tapi wajib **Python** — hanya memindah ketergantungan |
| **simple-git-hooks** | Ditolak | Berbasis Node, gugur alasan sama dengan Husky |
| **Git hooks native / tanpa tool** | Ditolak | Tidak ter-version, kehilangan auto-install & fitur penting |
| **Lefthook** | **Dipilih** | Binary mandiri tanpa runtime asing; jalan di Go & JS; config terpusat |

---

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

**Cara membaca tabel:** Husky unggul hanya di sisi "kenyamanan ekosistem" (popularitas).
Lefthook unggul di semua hal yang **menentukan tujuan kita** — terutama bisa dipakai backend Go
tanpa Node dan menyeragamkan kedua tim. Karena tujuannya keseragaman lintas stack, Lefthook menang.

---

## 6. Bukti (Proof of Concept)

Sudah diuji langsung, bukan sekadar teori:

- **Instalasi tanpa Node** di lingkungan Go — berhasil.
- **Migrasi Husky → Lefthook** di frontend — bersih, tanpa sisa konfigurasi lama.
- **Auto-install saat setup** — frontend otomatis via package manager; backend via satu perintah.
- **Pengecekan memblokir kode bermasalah** dan meloloskan kode bersih — sesuai harapan.
- **Kecepatan** — pengecekan pre-commit berjalan sangat cepat (di bawah 0,1 detik pada skala uji),
  jauh di dalam ambang yang dapat ditoleransi.
- **Kesehatan proyek** — Lefthook aktif dirilis, lisensi MIT (aman untuk penggunaan komersial).

Diperagakan pula pada **monorepo frontend (web + mobile)** dan **repo backend Go terpisah** —
keduanya dikelola satu jenis tool yang sama.

---

## 7. Biaya, Risiko & Mitigasi

| Hal | Penilaian | Mitigasi |
|-----|-----------|----------|
| Biaya migrasi FE | Kecil (1 hook + 1 baris config) | Sudah terbukti mulus di PoC |
| Backend | Nol migrasi (pasang dari nol) | — |
| Kurva belajar (format YAML) | Rendah | Template config seragam disediakan |
| Ekosistem lebih kecil dari Husky | Rendah | Dokumentasi resmi baik; config stabil |
| Salah pilih di kemudian hari | **Mudah dibalik** | Ganti git hooks = keputusan murah dibalik (menit, bukan hari) |

**Kesimpulan risiko:** rendah menyeluruh, dan sifatnya reversible.

---

## 8. Rekomendasi & Langkah Selanjutnya

**Rekomendasi:** setujui adopsi Lefthook untuk frontend dan backend.

Rencana penerapan (bertahap, aman):

1. **Backend (Go):** pasang Lefthook dari nol (via Homebrew/binary, tanpa Node) + setup otomatis.
2. **Frontend (JS):** migrasi dari Husky ke Lefthook (config setara, hapus Husky).
3. **Pantau 2–4 minggu.** Bila ada kendala tak terduga, kembalikan ke kondisi semula (murah & cepat).

**Yang dibutuhkan dari pengambil keputusan:** persetujuan untuk memulai langkah 1–2.

---

## Lampiran — Dokumen Detail (untuk yang ingin mendalami)

Rekam jejak R&D lengkap tersedia di repositori tim (folder R&D):

- Analisis kebutuhan & batasan
- Pertanyaan riset + kriteria sukses
- Kriteria pembatalan (kill criteria)
- Riset kelayakan + hasil Proof of Concept + pengukuran
- Keputusan final & ADR (Architecture Decision Record)
- Contoh konfigurasi siap-pakai (frontend & backend)
