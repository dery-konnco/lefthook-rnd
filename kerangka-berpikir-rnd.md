# Kerangka Berpikir dalam R&D

> Studi kasus: **Pemilihan git hooks manager (Lefthook)**.
> Kasusnya cuma bahan latihan — kerangkanya berlaku untuk pemilihan teknologi apa pun
> (database, framework, arsitektur, dsb).

Inti yang perlu diingat: yang membedakan pendekatan yang matang bukan kemampuan teknisnya,
tapi **urutan pertanyaan yang diajukan ke diri sendiri** sebelum menyentuh keyboard.

---

## Tahap 0 — Sebelum riset apa pun: "Kenapa kita ngelakuin ini?"

Jangan langsung googling "lefthook vs husky". Berhenti dulu:

> *"Sebentar. Husky kita sekarang bermasalah apa? Atau ini cuma karena aku lihat lefthook di Twitter?"*

Filter pertama dan paling penting. Dua kemungkinan:

- **Ada pain nyata** → "pre-commit lambat", "config husky ribet dirawat",
  "tim non-JS kesulitan" → R&D layak.
- **Tidak ada pain, cuma gatal teknologi baru** → **beranilah menghentikan R&D di sini.**
  Husky masih jalan? Sudahi. Waktu lebih baik dipakai ke hal lain.

**Kerangkanya:** *masalah dulu, teknologi belakangan.* Kalau tidak bisa menyebut masalah
konkret, R&D-nya belum layak dimulai.

---

## Tahap 1 — Ubah "rasa penasaran" jadi "pertanyaan yang bisa dijawab"

Ubah topik kabur jadi hipotesis yang bisa diuji:

> ❌ "Apakah lefthook lebih bagus?" (tidak bisa dijawab — 'bagus' itu apa?)
> ✅ "Apakah lefthook memangkas waktu pre-commit kita minimal 30%, tanpa nambah beban
>    maintenance, dan tim bisa adopsi < 1 hari?"

Sekarang ada **target yang bisa divonis benar/salah.** Tanpa ini, R&D ngambang selamanya.

---

## Tahap 2 — Tentukan "apa yang bikin aku bilang TIDAK"

Tulis **kondisi gagal duluan**, sebelum jatuh cinta pada solusi:

> *"Aku akan TOLAK lefthook kalau: setup di Windows tim ribet, atau CI harus diubah banyak,
> atau ternyata cuma hemat 2 detik yang tidak signifikan."*

Menetapkan kriteria tolak *sebelum* riset = melindungi diri dari bias
**sunk cost** ("aku sudah invest waktu, jadi harus kupakai").

---

## Tahap 3 — Riset dangkal dulu, bukan langsung ngoding

Sengaja **tunda tangan di keyboard.** Timebox misal 2 jam untuk:

- Baca dokumentasi resmi — *khusus* bagian relevan (paralel? migrasi dari husky?).
- Cek kesehatan proyek: commit terakhir kapan, issue open, ada yang sudah migrasi & nulis pengalaman?
- Cari **suara yang menentang** — "lefthook problems", "why we went back to husky".

> *"Aku bukan cari alasan buat pakai. Aku cari alasan buat TIDAK pakai.
> Kalau tetap lolos, baru dia kuat."*

---

## Tahap 4 — Baru eksperimen, dan yang paling berisiko duluan

Kalau lolos tahap 3, bikin PoC — tapi serang **bagian paling tidak pasti** lebih dulu:

> *"Yang paling aku ragu itu cross-platform di CI dan pengalaman fresh-clone buat anggota baru.
> Itu yang kutes DULUAN. Kalau di situ gagal, tak perlu buang waktu ngetes yang gampang."*

Kecenderungan umum: ngerjain yang gampang dulu. Yang lebih tepat: nyerang titik yang paling mungkin bikin proyek batal
— supaya kalau mau gagal, gagalnya **cepat dan murah** (*fail fast, fail cheap*).

---

## Tahap 5 — Ukur yang nyata, jujur pada angka

> *"Jangan bilang 'kayaknya lebih cepat'. Berapa detik? Ukur sepuluh kali, ambil angkanya."*

Jujur ke diri sendiri kalau hasilnya mengecewakan:

> *"Ternyata cuma hemat 1.5 detik. Hipotesisku (30%) gagal. Secara performa, tidak worth migrasi."*
> — dan itu **hasil R&D yang valid**, bukan kegagalan.

---

## Tahap 6 — Keputusan mempertimbangkan hal "membosankan"

Angka bukan segalanya. Timbang juga:

- Skill tim (mostly JS? husky familiar).
- Biaya migrasi vs manfaat.
- Exit cost (kalau nanti nyesel, susah balik?).
- Prinsip **"boring technology"**: untuk hal sepele seperti git hooks, apakah worth
  menambah 1 teknologi baru ke stack?

> *"Manfaatnya nyata tapi kecil. Biaya migrasi kecil. Tim gampang adaptasi. Oke, lanjut —
> tapi kalau manfaatnya kecil DAN migrasi mahal, aku akan bilang 'tetap husky'."*

---

## Tahap 7 — Tulis keputusannya, termasuk yang ditolak (ADR)

> *"6 bulan lagi ada yang tanya 'kenapa lefthook?'. Aku catat sekarang: kandidat yang
> dipertimbangkan, kenapa husky ditolak/dipilih, angka yang kudapat."*

Nilai R&D bukan cuma jawabannya — tapi **jejak berpikirnya**, supaya tim tak mengulang
jalan yang sama.

---

## Alur ringkas

```
Masalah nyata?  ──tidak──> STOP, jangan mulai
     │ ya
Ubah jadi pertanyaan yang bisa divonis benar/salah
     │
Tulis DULU: "apa yang bikin aku bilang tidak"
     │
Riset dangkal + sengaja cari bukti yang MELAWAN
     │
PoC: serang bagian paling berisiko duluan (fail fast)
     │
Ukur angka nyata, jujur walau mengecewakan
     │
Putuskan (timbang faktor membosankan, bukan cuma teknis)
     │
Dokumentasikan — termasuk yang ditolak & alasannya
```

---

## Tiga sikap yang menyatukan semuanya

1. **Masalah > teknologi** — jangan solusi cari masalah.
2. **Sengaja mencari bukti bahwa idemu salah** — bukan mencari pembenaran.
3. **Fail fast, fail cheap** — kalau mau gagal, gagal di awal & murah.

---

## Tambahan yang sering terlupa (pelengkap)

Bagian ini yang bikin kerangka jadi lebih utuh — sering dilewatkan bahkan oleh yang sudah mid-level:

### A. "Do nothing" selalu jadi kandidat yang sah
Opsi paling gampang dilupakan: **tidak melakukan apa-apa / tetap Husky.**
Setiap perbandingan harus memasukkan status quo sebagai kandidat resmi, bukan cuma
"A vs B". Sering kali jawaban terbaik adalah "belum saatnya pindah".

### B. Pintu satu arah vs pintu dua arah (reversibility)
Keputusan yang **mudah dibatalkan** (two-way door) tidak butuh riset berlebihan —
putuskan cepat, coba, balik kalau salah. Ganti git hooks itu *two-way door*: murah dibalik.
Keputusan **sulit dibalik** (pilih database utama, bahasa inti) butuh riset jauh lebih dalam.
Sesuaikan kedalaman R&D dengan seberapa mahal salahnya.

### C. Batasi ruang lingkup PoC (anti scope-creep)
PoC gampang melebar jadi "sekalian implementasi beneran". Jaga PoC tetap
**minimal & sekali buang** — cukup untuk menjawab hipotesis, lalu dihapus.
PoC bukan produk.

### D. Cari pendapat kedua sebelum mengetuk palu
Sebelum keputusan final, tunjukkan temuan ke 1–2 rekan. Bukan minta izin —
minta orang yang mencoba **mematahkan** kesimpulanmu. Bias kita paling tidak terlihat
oleh diri sendiri.

### E. Reproducibility
Eksperimen harus bisa diulang orang lain: catat versi tool, OS, config, data uji.
"Di laptopku cepat" bukan hasil yang valid.

### F. Komunikasi & ekspektasi stakeholder
R&D tidak dijanjikan pasti berhasil. Update progres berkala (walau hasilnya "belum ketemu"),
dan bisa jelaskan trade-off teknis ke non-teknis (atasan/produk).

### G. Intellectual honesty
- Berani bilang "aku salah / pendekatanku gagal".
- Tidak jatuh cinta pada solusi sendiri.
- Skeptis pada hasil yang "kelihatan terlalu bagus".

---

## Jadi, apakah kerangka ini sudah lengkap?

Sudah cukup lengkap untuk dipakai sehari-hari — mencakup **metode** (Tahap 0–7),
**alur**, **sikap**, dan **pelengkap** (A–G). Yang sengaja *tidak* dibahas dalam
karena di luar konteks "R&D pemilihan teknologi":

- Detail teknis mendalam per-tool (benchmark angka, config final) — itu output PoC, bukan kerangka.
- Manajemen tim/anggaran R&D skala besar (riset jangka panjang, paten, dsb).
- Riset ilmiah formal (literatur akademik, peer review jurnal).

Untuk konteksmu — **memilih teknologi yang akan dipakai** — ini sudah mencakup
yang perlu. Sisanya tinggal dijalankan pada kasus nyata.
