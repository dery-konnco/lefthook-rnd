# Tahap 6 — Keputusan Final

> Dokumentasi hasil **Tahap 6** dari R&D pemilihan git hooks manager.
> Keputusan berdasarkan **bukti PoC**, bukan teori awal.
> Tanggal: 2026-07-01

---

## Tujuan tahap ini

Menimbang seluruh bukti (Tahap 0–5) dan menjatuhkan keputusan final: **maju dengan
Lefthook**, atau **jatuh ke rencana cadangan**. Termasuk pertimbangan faktor
"membosankan" (skill tim, biaya, exit cost), bukan sekadar teknis.

---

## Rekap status pertanyaan riset (Q1–Q6)

| # | Pertanyaan | Status |
|---|-----------|--------|
| Q1 | Jalan di Go tanpa Node | ✅ Terbukti |
| Q2 | Migrasi FE dari Husky, perilaku identik | ✅ Terbukti |
| Q3 | Config seragam & mudah dirawat | ✅ Terbukti |
| Q4 | Auto-install saat clone (FE `prepare`, BE Makefile) | ✅ Terbukti |
| Q5 | Tidak mengganggu (±0.07 dtk, skip tersedia) | ✅ Terbukti |
| Q6 | Cross-platform | ⚪ N/A (tim mac/Linux) |

**Ambang "terbukti" dari Tahap 1 terpenuhi:** Q1–Q4 ✅, Q5 ✅, Q6 N/A.

## Rekap status kill criteria (K1–K6)

| # | Deal-breaker | Status |
|---|-------------|--------|
| K1 | Tetap butuh Node | ✅ Tidak terpicu (brew + repo Go tanpa Node) |
| K2 | Tak bisa jalankan tooling Go | ✅ Tidak terpicu (blocking terbukti) |
| K3 | Hook FE tak bisa direplikasi / sisa Husky | ✅ Tidak terpicu (migrasi bersih) |
| K4 | Tak ada auto-install praktis | ✅ Tidak terpicu (`prepare` + `make setup`) |
| K5 | Gagal di OS tim | ⚪ N/A |
| K6 | Proyek tak sehat | ✅ Tidak terpicu (v2.1.9, MIT, aktif) |

**Tidak ada satu pun deal-breaker terpicu.**

---

## Pertimbangan faktor "membosankan"

- **Skill tim:** config YAML mudah; FE sudah familiar konsep hooks (dari Husky). Kurva rendah.
- **Biaya migrasi:** BE nol (greenfield); FE hanya 1 hook + ganti `prepare`. Kecil, sekali bayar.
- **Exit cost:** rendah — keputusan pintu-dua-arah. Bila perlu balik, `.husky/` + `prepare: husky`
  dikembalikan dalam hitungan menit.
- **Ketergantungan:** Lefthook binary tunggal, MIT, maintainer aktif. Risiko rendah.

---

## Risiko tersisa (diterima, dengan mitigasi)

1. **Perintah asli belum diuji di mesin ber-Go lengkap** (PoC pakai stand-in).
   → Mitigasi: verifikasi sekali di repo nyata saat rollout (risiko rendah, ganti baris `run:`).
2. **Performa repo nyata > PoC.**
   → Mitigasi: filter staged + paralel + tugas berat di `pre-push` (W1 Tahap 2).
3. **Auto-install Go via Makefile perlu disiplin `make setup`** (tak seotomatis npm).
   → Mitigasi: dokumentasikan di README repo + onboarding.

Semua risiko tersisa berlevel **warning**, bukan deal-breaker.

---

## KEPUTUSAN FINAL

> # ✅ ADOPSI LEFTHOOK
>
> Untuk kedua repo (**backend Go** dan **frontend JS**), sebagai git hooks manager
> tunggal yang seragam. Husky di FE dimigrasikan ke Lefthook; BE memasang Lefthook
> dari nol via Makefile.
>
> **Dasar:** semua pertanyaan riset terbukti, tidak ada kill criteria terpicu, dan
> keunggulan inti (satu tool seragam yang jalan di Go tanpa Node) langsung menjawab
> tujuan proyek. Risiko tersisa kecil dan termitigasi.

Detail keputusan formal → [Tahap 7 — ADR](tahap-7-adr.md).

---

## Rencana rollout (ringkas)

1. **FE:** terapkan [`contoh-config/frontend-js/`](contoh-config/frontend-js/) — pasang
   `lefthook.yml`, ubah `prepare`, hapus Husky (`.husky/` + devDep + `core.hooksPath`).
2. **BE:** terapkan [`contoh-config/backend-go/`](contoh-config/backend-go/) — pasang
   `lefthook.yml`, tambah target `setup` di Makefile.
3. Ganti perintah stand-in dengan asli (`gofmt`/`go vet`/`go test`, `eslint`/`prettier`/`syncpack`).
4. Verifikasi sekali di tiap repo; umumkan langkah `make setup` / `pnpm install` ke tim.
5. Pantau 2–4 minggu (reversal trigger Tahap 2 tetap berlaku).
