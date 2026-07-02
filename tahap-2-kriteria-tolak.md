# Tahap 2 — Kriteria Tolak (Kill Criteria)

> Dokumentasi hasil **Tahap 2** dari R&D pemilihan git hooks manager.
> Mengacu ke kerangka di [kerangka-berpikir-rnd.md](kerangka-berpikir-rnd.md),
> keputusan [tahap-0-analisis-kebutuhan.md](tahap-0-analisis-kebutuhan.md),
> dan pertanyaan riset [tahap-1-pertanyaan-riset.md](tahap-1-pertanyaan-riset.md).
> Tanggal: 2026-07-01

---

## Tujuan tahap ini

Tahap 0 sudah condong kuat ke **Lefthook**. Bahaya di titik ini: begitu kita mulai
invest waktu membangun PoC, muncul bias **sunk cost** — otak otomatis membela pilihan
sendiri dan mengabaikan sinyal jelek.

Penangkalnya: **tuliskan kondisi gagal DULUAN, sebelum PoC.** Kalau salah satu
*kill criteria* terbukti, kita berani membatalkan Lefthook walaupun sudah terlanjur
condong — tanpa gengsi.

> Aturan main: kill criteria ini **disepakati sekarang**, bukan dikarang belakangan
> saat hasilnya sudah kelihatan. Ini yang menjaga R&D tetap jujur.

---

## A. Kill criteria — DEAL-BREAKER (jika terbukti → batalkan / tinjau ulang Lefthook)

Masing-masing terkait sub-pertanyaan di Tahap 1 (Q1–Q6).

| # | Kondisi yang membatalkan Lefthook | Cara deteksi (di PoC) | Terkait |
|---|-----------------------------------|-----------------------|:-------:|
| K1 | **Lefthook ternyata tetap memaksa Node/runtime asing** untuk instalasi/eksekusi di repo Go (bukan binary mandiri) | Coba install via jalur non-npm (binary/brew/go install); pastikan hooks jalan tanpa `package.json` | Q1 |
| K2 | **Tidak bisa menjalankan tooling Go standar** (`gofmt`/`go vet`/`go test`) sebagai hook, atau tidak bisa memblokir pelanggaran | Buat commit kotor → harus diblokir; commit bersih → lolos | Q1 |
| K3 | **Hook Husky FE tidak bisa direplikasi** di Lefthook dengan perilaku sama, ATAU Husky tak bisa dicopot tanpa bentrok | Pindahkan `pre-push` (syncpack) → bandingkan hasil; hapus Husky → cek sisa | Q2 |
| K4 | **Tidak ada auto-install saat clone yang praktis** — tiap developer wajib memasang hook manual satu per satu | Clone bersih → 1 langkah setup → hooks harus aktif | Q4 |
| K5 | **Gagal total di OS yang dipakai tim** (mac/Linux) tanpa workaround wajar → **risiko rendah** (tim dikonfirmasi tanpa Windows; K5 nyaris N/A) | Verifikasi ringan di mac/Linux saat PoC | Q6 (N/A) |
| K6 | **Proyek Lefthook tidak sehat** — tidak dimaintain, ada isu keamanan serius, atau lisensi tidak cocok | Cek commit terakhir, issue keamanan, lisensi | — |

**Aturan:** jika **satu saja** K1–K6 terbukti dan **tidak ada mitigasi wajar**, maka
arah Lefthook **dibatalkan** → jatuh ke alternatif (lihat rencana cadangan di bawah).

> **Update pasca Tahap 3 (riset dangkal):** **K1 ✅ lolos** (Lefthook binary standalone,
> install tanpa Node terbukti) dan **K6 ✅ lolos** (v2.1.9, MIT, aktif dirilis).
> **K4** ditemukan sebagai titik risiko utama: auto-install tidak otomatis — ada
> mitigasi (`prepare` di FE, Makefile di BE), jadi belum terpicu, tapi jadi fokus PoC.
> Detail: [tahap-3-riset-dangkal.md](tahap-3-riset-dangkal.md).

---

## B. Warning criteria — KUNING (bukan pembatal; sesuaikan + mitigasi)

Hal-hal yang **mengganggu tapi tidak fatal**. Bukan alasan membatalkan; cukup dicatat
& dimitigasi.

| # | Kondisi | Mitigasi | Terkait |
|---|---------|----------|:-------:|
| W1 | `pre-commit` lebih lambat dari target (~5 dtk) tapi masih dapat ditoleransi | Pindahkan tugas berat ke `pre-push`; manfaatkan `parallel: true` & filter `glob` | Q5 |
| W2 | Sebagian tim resisten karena harus belajar YAML | Sediakan template `lefthook.yml` seragam + dokumentasi singkat | Q3 |
| W3 | Instalasi binary butuh langkah ekstra di CI | Tambahkan satu step install di pipeline; dokumentasikan | Q6 |
| W4 | Migrasi 1 hook di FE butuh koordinasi tim | Komunikasikan lebih awal; lakukan saat window yang tenang | Q2 |

> Prinsip: **jangan mengubah warning jadi deal-breaker di tengah jalan.** Kalau sudah
> disepakati sebagai "kuning", perlakukan sebagai kuning.

---

## C. Yang BUKAN alasan tolak (anti geser gawang)

Ditegaskan supaya keputusan tidak "digeser gawangnya" saat PoC:

- **"Husky lebih populer / lebih familiar"** — sudah ditimbang & kalah di Tahap 0
  (ranah kenyamanan, bukan syarat wajib). Bukan alasan membatalkan Lefthook.
- **"Harus belajar YAML"** — biaya kecil sekali-bayar (lihat W2), bukan deal-breaker.
- **"FE harus migrasi dari Husky"** — sudah diterima sebagai biaya kecil di Tahap 0.
- **"Lefthook lebih muda / komunitas lebih kecil"** — relevan hanya jika berujung
  proyek tak sehat (itu ditangani K6), bukan sekadar soal jumlah bintang.

---

## D. Reversal trigger (karena ini keputusan pintu-dua-arah)

Ganti git hooks itu murah dibalik. Maka selain kill criteria pra-adopsi, kita juga
sepakati **kapan roll back setelah adopsi**:

- Dalam **2–4 minggu pertama** pemakaian, jika muncul K1–K5 yang lolos dari PoC
  (mis. baru ketahuan di mesin developer tertentu), **kembalikan** repo terkait ke
  Husky/native tanpa drama. Biaya balik kecil — itu justru alasan kita berani maju cepat.

---

## E. Rencana cadangan (jika Lefthook batal)

Jika kill criteria memukul Lefthook, urutan mundur yang sudah dipikirkan:

1. **Per-stack terbaik (lepas syarat seragam)** — FE tetap Husky, BE pakai native
   `core.hooksPath` + script. Kehilangan keseragaman, tapi setiap sisi tetap jalan.
2. **pre-commit (pre-commit.com)** — jika tim bersedia menerima ketergantungan Python
   demi keseragaman lintas stack.

> Catatan: kedua cadangan ini **lebih buruk** dari Lefthook untuk tujuan kita
> (lihat Tahap 0), jadi hanya dipakai bila Lefthook benar-benar gugur.

---

## F. Keputusan Tahap 2

> **Kriteria tolak sudah ditetapkan di muka (K1–K6 deal-breaker, W1–W4 warning).**
>
> Lefthook **lanjut ke PoC** dengan syarat: PoC wajib menguji langsung K1–K5
> (K6 cukup riset dokumen). Bila tak ada deal-breaker yang terpicu, arah Lefthook
> dikonfirmasi. Bila ada dan tanpa mitigasi wajar → jatuh ke rencana cadangan (E).

---

## Langkah berikutnya

- **Tahap 3 (riset dangkal)** — verifikasi cepat K6 (kesehatan proyek Lefthook) &
  jalur instalasi non-Node, lalu
- **Tahap 4 (PoC)** — buktikan Q1–Q6 sambil secara khusus menyerang K1–K5;
  dahulukan yang paling berisiko (K4 auto-install lintas repo & K3 migrasi FE).
