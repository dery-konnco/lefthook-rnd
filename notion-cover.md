# R&D — Git Hooks Manager (Lefthook)

Dokumentasi keputusan & panduan pemakaian git hooks manager untuk tim
**Frontend (JS)** dan **Backend (Go)**.

> **Kesimpulan:** kami mengadopsi **Lefthook** sebagai git hooks manager standar — satu tool
> seragam yang berjalan di Go tanpa memaksa Node, dan tetap mulus untuk frontend JS.

---

## Isi

- **Ringkasan Keputusan (untuk stakeholder)** — kenapa Lefthook, perbandingan, biaya & risiko.
  → *lihat sub-halaman: "Ringkasan Keputusan"*
- **Cara Pakai (untuk engineer)** — instalasi & pemakaian sehari-hari di repo FE & BE.
  → *lihat sub-halaman: "Cara Pakai Lefthook"*

---

## Status

| Hal | Nilai |
|-----|-------|
| Keputusan | Adopsi Lefthook |
| Cakupan | Frontend (JS, monorepo) + Backend (Go, repo terpisah) |
| Sifat keputusan | Mudah dibalik (risiko rendah) |
| Bukti | Proof of Concept nyata (lihat Ringkasan Keputusan §6) |
