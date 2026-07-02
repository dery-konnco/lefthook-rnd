# R&D — Pemilihan Git Hooks Manager

Dokumentasi R&D untuk memilih git hooks manager yang **seragam** untuk tim
**frontend (JS)** dan **backend (Go)**.

---

## Ringkasan eksekutif

- **Masalah:** butuh git hooks manager yang seragam lintas dua stack (JS + Go).
- **Batasan mati:** project Go tidak butuh Node — jangan paksa install Node demi hooks.
- **KEPUTUSAN FINAL:** ✅ **ADOPSI LEFTHOOK** untuk kedua repo. Semua tahap R&D
  (0–7) selesai. Keputusan formal: [ADR-001](tahap-7-adr.md).
- **Dasar:** PoC nyata membuktikan Q1–Q5 (Q6 N/A) & tidak ada kill criteria terpicu —
  jalan di Go tanpa Node, migrasi FE dari Husky tanpa sisa, auto-install FE+BE,
  pre-commit ±0.07 dtk. Proyek Lefthook sehat (v2.1.9, MIT, aktif).

---

## Urutan baca

1. [kerangka-berpikir-rnd.md](kerangka-berpikir-rnd.md) — kerangka berpikir R&D (metode umum, dasar semua tahap)
2. [tahap-0-analisis-kebutuhan.md](tahap-0-analisis-kebutuhan.md) — masalah, batasan, perbandingan kandidat, keputusan awal
3. [tahap-1-pertanyaan-riset.md](tahap-1-pertanyaan-riset.md) — pertanyaan riset Q1–Q6 + kriteria sukses + scope hook
4. [tahap-2-kriteria-tolak.md](tahap-2-kriteria-tolak.md) — kill criteria (kapan Lefthook dibatalkan)
5. [tahap-3-riset-dangkal.md](tahap-3-riset-dangkal.md) — verifikasi cepat: kesehatan proyek, install non-Node, temuan auto-install
6. [tahap-4-poc.md](tahap-4-poc.md) — PoC nyata: bukti Q1–Q6 & serangan ke K1–K5
7. [tahap-5-pengukuran.md](tahap-5-pengukuran.md) — angka performa nyata
8. [tahap-6-keputusan-final.md](tahap-6-keputusan-final.md) — keputusan final berbasis bukti
9. [tahap-7-adr.md](tahap-7-adr.md) — **ADR-001** (keputusan formal)
10. [contoh-config/](contoh-config/) — config Lefthook siap-pakai tingkat expert (BE Go + FE JS):
    jobs/group, skip CI & merge/rebase, commit-msg tanpa Node, tags, fail_text,
    local override, remotes — sudah divalidasi `lefthook validate`

## Contoh implementasi (project nyata)

- [nx-monorepo-demo/](nx-monorepo-demo/) — monorepo NX **web + mobile** (JS/TS), Lefthook JS-only
- [go-service-demo/](go-service-demo/) — service **Golang** (repo terpisah), Lefthook tanpa Node

## Dokumentasi untuk dibagikan (Notion)

- [notion-dokumentasi-lengkap.md](notion-dokumentasi-lengkap.md) — 1 halaman: Kenapa + Cara Pakai
- [dokumentasi-stakeholder.md](dokumentasi-stakeholder.md) — ringkasan "kenapa" (stakeholder)
- [cara-pakai-lefthook.md](cara-pakai-lefthook.md) — panduan pemakaian (engineer)

---

## Status tiap tahap

| Tahap | Judul | Status |
|-------|-------|--------|
| Kerangka | Kerangka berpikir R&D | ✅ Selesai |
| 0 | Analisis kebutuhan | ✅ Selesai |
| 1 | Pertanyaan riset & kriteria sukses | ✅ Selesai |
| 2 | Kriteria tolak | ✅ Selesai |
| 3 | Riset dangkal (kesehatan proyek + jalur install non-Node) | ✅ Selesai |
| 4 | PoC (buktikan Q1–Q6, serang K1–K5) | ✅ Selesai |
| 5 | Ukur angka nyata | ✅ Selesai |
| 6 | Keputusan final (berbasis bukti) | ✅ Selesai |
| 7 | ADR / dokumentasi final | ✅ Selesai |

---

## Konteks tim (terkonfirmasi)

- **OS:** seluruh developer mac/Linux — **tidak ada Windows** (Q6 = N/A, K5 risiko rendah).
- **Scope hook PoC (dikunci):**
  - Backend (Go): `pre-commit` = `gofmt` + `go vet`; `pre-push` = `go test ./...`
  - Frontend (JS): `pre-commit` = lint+format file staged (`eslint`/`prettier` via `{staged_files}` bawaan Lefthook, menggantikan lint-staged); `pre-push` = `pnpm syncpack list-mismatches`
- **Sifat keputusan:** pintu-dua-arah (murah dibalik) → tidak perlu over-research.

---

## Item terbuka (sisa — organisasi, bukan teknis)

Sudah tertutup: performa (Tahap 5, ±0.07 dtk), OS tim (mac/Linux), scope hook (dikunci).

Sisa (keputusan organisasi saat rollout):

- [ ] **Status `nodemon` di BE** — masih dipakai aktif atau peninggalan? (tidak
  mengubah keputusan; hanya mempertegas seberapa jauh tim menjauh dari Node)
- [ ] **Hubungan hooks vs CI** — pastikan hooks lokal = pelengkap cepat, bukan
  duplikat/pengganti cek CI
- [ ] **Approver migrasi FE** — siapa yang menyetujui pelepasan Husky di repo FE

---

## Langkah berikutnya (rollout)

R&D selesai — keputusan: adopsi Lefthook. Rollout:

1. **FE:** terapkan [`contoh-config/frontend-js/`](contoh-config/frontend-js/); hapus Husky.
2. **BE:** terapkan [`contoh-config/backend-go/`](contoh-config/backend-go/); tambah `make setup`.
3. Ganti perintah stand-in → asli (`gofmt`/`go vet`/`go test`, `eslint`/`prettier`/`syncpack`),
   verifikasi sekali di repo nyata.
4. Umumkan langkah setup ke tim; pantau 2–4 minggu (reversal trigger tetap berlaku).
