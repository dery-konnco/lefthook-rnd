# Tahap 3 — Riset Dangkal (Shallow Research)

> Dokumentasi hasil **Tahap 3** dari R&D pemilihan git hooks manager.
> Mengacu ke [kerangka-berpikir-rnd.md](kerangka-berpikir-rnd.md),
> [tahap-0](tahap-0-analisis-kebutuhan.md), [tahap-1](tahap-1-pertanyaan-riset.md),
> [tahap-2](tahap-2-kriteria-tolak.md).
> Tanggal: 2026-07-01

---

## Tujuan tahap ini

Sebelum invest waktu membuat PoC, verifikasi cepat (timebox) hal-hal yang bisa
**membatalkan Lefthook lebih awal & murah** — tanpa menyentuh keyboard untuk coding.
Fokus: kill criteria yang bisa dicek lewat riset dokumen (**K6**, **K1**), dan
**sengaja mencari bukti yang melawan** pilihan Lefthook.

Timebox: singkat. Begitu tidak ada deal-breaker, berhenti dan lanjut ke PoC.

---

## Temuan 1 — Kesehatan proyek Lefthook (menjawab K6) → ✅ LOLOS

- **Versi terbaru:** v2.1.9 (rilis Mei 2026) — masih aktif dirilis.
- **Maintainer:** Evil Martians; kadens rilis teratur sepanjang 2026.
- **Lisensi:** **MIT** (cocok untuk penggunaan komersial/internal).
- **Distribusi:** tersedia via GitHub releases, Homebrew, apt, npm, PyPI, mise.

**Vonis K6:** proyek **sehat & terawat**, bukan proyek mati. Tidak ada deal-breaker.

---

## Temuan 2 — Instalasi tanpa Node (menjawab K1) → ✅ LOLOS

Lefthook adalah **binary Go standalone, dependency-free**. Bisa dipasang tanpa Node:

```bash
brew install lefthook          # macOS / Linux (Homebrew)
go install github.com/evilmartians/lefthook@latest   # via Go toolchain
# atau unduh binary dari GitHub releases → taruh di $PATH → `lefthook self-update`
# apt juga tersedia untuk distro Debian
```

Tersedia juga sebagai paket npm (opsional) — tapi **tidak wajib**. Untuk backend Go,
jalur `brew`/`go install`/binary memenuhi syarat **tanpa memaksa Node**.

**Vonis K1:** batasan mati Tahap 0 **terkonfirmasi aman** — Lefthook betul bisa jalan
tanpa Node. Tidak ada deal-breaker.

---

## Temuan 3 — BUKTI YANG MELAWAN (auto-install) → ⚠️ jadi fokus PoC

Ini hasil dari sengaja mencari keluhan ("cari alasan untuk TIDAK pakai").

**Keluhan paling sering tentang Lefthook:** hooks **tidak otomatis ter-install saat
`clone`/`npm install`** secara default. Harus menjalankan `lefthook install` sekali.
Berbeda dari Husky yang otomatis via script `prepare` npm.

**Dampak ke kita (menyentuh Q4 / K4):**

| Sisi | Mekanisme auto-install | Catatan |
|------|------------------------|---------|
| Frontend (JS) | Tambahkan `"prepare": "lefthook install"` di `package.json` | Sama persis mekanisme yang dipakai Husky → mulus |
| Backend (Go) | **Tidak ada** post-install package manager seperti npm. Andalkan **Makefile target** atau langkah setup terdokumentasi (`lefthook install`) | Sedikit kurang seamless — perlu diverifikasi di PoC |

**Penilaian:** ini **BUKAN deal-breaker (K4 tidak terpicu)** — auto-install *praktis*
tetap ada (via `prepare` di FE, via Makefile/`make setup` di BE). Tapi ini menurunkan
"kemulusan" di sisi Go dan menjadi **titik paling berisiko yang PoC wajib buktikan**.

Diperlakukan sebagai **warning** (setara W-level di Tahap 2), bukan pembatal.

---

## Status kill criteria setelah Tahap 3

| Kill criteria | Status pra-PoC |
|---------------|----------------|
| K1 — tetap butuh Node | ✅ Lolos (binary standalone terkonfirmasi) |
| K2 — tak bisa jalankan tooling Go | 🔲 Diuji di PoC |
| K3 — hook FE tak bisa direplikasi | 🔲 Diuji di PoC (prioritas) |
| K4 — tak ada auto-install praktis | ⚠️ Ada mitigasi; **fokus utama PoC** (khususnya sisi Go) |
| K5 — gagal di OS tim | ✅ Risiko rendah (tim mac/Linux, N/A Windows) |
| K6 — proyek tak sehat | ✅ Lolos (v2.1.9, MIT, aktif) |

**Tidak ada deal-breaker yang terpicu di riset dangkal.** Arah Lefthook bertahan.

---

## Keputusan Tahap 3

> **Lanjut ke PoC.** Riset dangkal tidak menemukan pembatal: proyek sehat (K6),
> instalasi tanpa Node terbukti (K1). Satu bukti yang melawan (auto-install tidak
> otomatis) bukan deal-breaker karena ada mitigasi jelas — tapi **dijadikan fokus
> PoC**, terutama pengalaman auto-install di repo Go (via Makefile).

---

## Fokus PoC (Tahap 4), diprioritaskan berdasarkan risiko

1. **K4 / Q4 — auto-install lintas repo**, khususnya sisi **Go** (Makefile) — risiko tertinggi.
2. **K3 / Q2 — migrasi FE dari Husky tanpa sisa** (`prepare: lefthook install`, hapus `.husky/`).
3. **K2 / Q1 — tooling Go sebagai hook** (`gofmt`/`go vet`/`go test`) memblokir pelanggaran.
4. Q3 (keseragaman config) & Q5 (performa + skip) menyusul.

---

## Sumber

- [Releases · evilmartians/lefthook](https://github.com/evilmartians/lefthook/releases)
- [evilmartians/lefthook (GitHub)](https://github.com/evilmartians/lefthook)
- [Install Lefthook (dok resmi)](https://lefthook.dev/install/)
- [husky vs lefthook vs lint-staged 2026 — PkgPulse](https://www.pkgpulse.com/guides/husky-vs-lefthook-vs-lint-staged-git-hooks-nodejs-2026)
- [Lefthook vs Husky — Gazar](https://gazar.dev/devops/lefthook-vs-husky-git-hooks/)
