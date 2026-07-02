# Tahap 5 — Pengukuran (Angka Nyata)

> Dokumentasi hasil **Tahap 5** dari R&D pemilihan git hooks manager.
> Menjawab Q5 (performa) dengan angka, bukan kira-kira.
> Tanggal: 2026-07-01

---

## Tujuan tahap ini

Prinsip kerangka: *"jangan bilang kayaknya lebih cepat — berapa detik? Ukur."*
Tahap ini mencatat angka nyata dari PoC.

---

## Angka terukur (dari PoC Tahap 4)

| Metrik | Hasil |
|--------|-------|
| Instalasi Lefthook (brew, sekali) | ~beberapa detik, sekali seumur setup mesin |
| `lefthook install` / `make setup` | < 1 detik |
| **`pre-commit` (2 command paralel) + commit** | **±0.07 detik** |
| Eksekusi hook `pre-commit` saja (paralel) | 0.02–0.03 detik total |
| Tiap command (`fmt`, `vet`, `lint`, `format`) | 0.01–0.02 detik |
| `pre-push` (syncpack sim) | 0.04–0.05 detik |

**Target Q5:** `pre-commit` ≤ ~5 detik. **Hasil:** ±0.07 detik — **jauh di bawah target.** ✅

---

## Bukti eksekusi paralel

Output Lefthook menampilkan beberapa command selesai dalam total waktu ≈ waktu command
terlama (bukan penjumlahan), menandakan paralelisme bekerja:

```
summary: (done in 0.02 seconds)
🥊 vet (0.01 seconds)
🥊 fmt (0.01 seconds)
```
Dua command (0.01s + 0.01s) selesai dalam total **0.02s**, bukan 0.02s berurutan-menumpuk.

---

## Catatan kejujuran atas angka ini

Angka di atas berasal dari **file PoC yang kecil** dan **perintah stand-in** yang ringan.
Di repo nyata, angka akan lebih besar karena:

- `go vet ./...` dan `go test ./...` memindai paket sungguhan (bisa detik-an).
- `eslint`/`prettier` pada banyak file staged butuh waktu lebih.

**Namun** dua sifat Lefthook menjaga tetap cepat:

1. **Filter `{staged_files}`** — hanya file yang di-*stage* yang diproses, bukan seluruh repo.
2. **`parallel: true`** — command berjalan bersamaan.

**Mitigasi bila `pre-commit` mulai terasa berat (warning W1 di Tahap 2):** pindahkan
tugas berat (mis. `go test`, typecheck penuh) ke `pre-push`, sisakan `pre-commit` untuk
fmt/lint cepat pada file staged saja. Struktur config sudah menyiapkan ini (`go test`
memang sudah di `pre-push`).

---

## Kesimpulan Tahap 5

> Performa **memenuhi Q5 dengan sangat longgar** pada skala PoC (±0.07 dtk vs target 5 dtk).
> Risiko performa di repo nyata **rendah & termitigasi** oleh filter staged + paralel +
> penempatan tugas berat di `pre-push`. Angka final di repo nyata dicatat ulang saat rollout.
