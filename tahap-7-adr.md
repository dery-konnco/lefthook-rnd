# Tahap 7 — ADR-001: Git Hooks Manager

> **Architecture Decision Record** — dokumen keputusan formal, capstone dari R&D.
> Format ADR standar. Ini yang dibaca 6 bulan lagi saat ada yang bertanya "kenapa Lefthook?".

---

- **ADR:** 001
- **Judul:** Adopsi Lefthook sebagai git hooks manager seragam (FE JS + BE Go)
- **Status:** ✅ **Accepted** (2026-07-01)
- **Pengambil keputusan:** Tim engineering (FE + BE)
- **Tag:** tooling, git-hooks, developer-experience

---

## Konteks

Tim memiliki dua stack:
- **Frontend** berbasis JS (Node/pnpm) — sudah memakai **Husky v9** dengan hook
  `pre-push` (`pnpm syncpack list-mismatches`).
- **Backend** berbasis Go — **belum** punya git hooks manager, dan **tidak memakai Node**.

Kebutuhan: satu git hooks manager yang **seragam** untuk kedua tim, agar aturan
(format, lint, test sebelum commit/push) konsisten dan ter-*version* + auto-install.

**Batasan mati:** memasang Husky di repo Go berarti memaksa install **Node** hanya
demi hooks — sesuatu yang tidak dibutuhkan project Go. Ini tidak dapat diterima.

## Keputusan

**Mengadopsi [Lefthook](https://lefthook.dev) (v2.x, oleh Evil Martians, lisensi MIT)
sebagai git hooks manager tunggal untuk kedua repo.**

- FE: migrasi dari Husky → Lefthook (`prepare: lefthook install`, hapus `.husky/`).
- BE: pasang Lefthook dari nol, auto-install via target `make setup`.
- Config disimpan di `lefthook.yml` per repo dengan struktur seragam.

## Alternatif yang dipertimbangkan

| Alternatif | Alasan ditolak |
|-----------|----------------|
| **Husky** (tetap/di-adopsi semua) | Wajib Node → melanggar batasan mati di repo Go |
| **simple-git-hooks** | Berbasis Node — gugur alasan sama |
| **pre-commit (pre-commit.com)** | Bebas Node tapi wajib **Python** di semua mesin — hanya memindah ketergantungan |
| **Native `core.hooksPath` + script** | Kehilangan auto-install, filter staged, paralel, config terpusat |
| **Do nothing** | Bertentangan dengan tujuan menstandarkan hooks lintas tim |

## Konsekuensi

### Positif
- **Satu tool seragam** untuk FE & BE — aturan & cara kerja konsisten.
- **Bebas Node di backend Go** — batasan mati terpenuhi (install via brew/binary).
- **Eksekusi paralel** + **filter staged bawaan** → pre-commit cepat (±0.07 dtk di PoC).
- **`stage_fixed`** — formatter auto re-stage tanpa lint-staged terpisah.
- **Config terpusat** di satu `lefthook.yml` per repo, mudah dirawat.
- **Exit cost rendah** — pintu-dua-arah, mudah dibalik ke Husky bila perlu.

### Negatif / biaya
- **Auto-install Go tidak seotomatis npm** — perlu `make setup` (didokumentasikan).
- **Ekosistem lebih kecil** dari Husky (mitigasi: dokumentasi resmi baik, config stabil).
- **Kurva belajar YAML** kecil bagi tim (mitigasi: template config seragam).
- Migrasi FE butuh koordinasi kecil (1 hook + `prepare`).

### Netral
- Menambah satu dependensi tool baru (binary), diimbangi dihapusnya Husky di FE.

## Kepatuhan / verifikasi

Diverifikasi lewat PoC (Tahap 4): instalasi non-Node, blocking, paralel, `stage_fixed`,
auto-install (FE `prepare` + BE Makefile), migrasi Husky tanpa sisa, dan skip darurat —
semua **terbukti nyata**. Tooling `gofmt`/`eslint`/`syncpack` distand-in di PoC; diganti
perintah asli saat rollout (risiko rendah).

## Referensi

- [Lefthook — situs & dokumentasi](https://lefthook.dev)
- [evilmartians/lefthook (GitHub)](https://github.com/evilmartians/lefthook)
- Riwayat R&D: [Tahap 0](tahap-0-analisis-kebutuhan.md) · [1](tahap-1-pertanyaan-riset.md) ·
  [2](tahap-2-kriteria-tolak.md) · [3](tahap-3-riset-dangkal.md) ·
  [4 (PoC)](tahap-4-poc.md) · [5 (ukur)](tahap-5-pengukuran.md) · [6 (keputusan)](tahap-6-keputusan-final.md)
- Config siap-pakai: [`contoh-config/`](contoh-config/)
