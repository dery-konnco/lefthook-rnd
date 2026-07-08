# Tahap 0 — Analisis Kebutuhan Git Hooks Manager

> Dokumentasi hasil **Tahap 0** dari R&D pemilihan git hooks manager.
> Mengacu ke kerangka di [kerangka-berpikir-rnd.md](kerangka-berpikir-rnd.md).
> Tanggal: 2026-07-01

---

## 1. Masalah yang mau dipecahkan

Tim butuh **git hooks manager yang seragam** untuk dua tim dengan stack berbeda:

- **Tim Frontend** — berbasis JS (ekosistem Node/npm)
- **Tim Backend** — Go (tidak memakai Node)

Git hooks native (`.git/hooks/`) tidak ikut ter-commit, jadi tidak bisa dibagikan &
tidak konsisten antar anggota tim. Butuh tool yang membuat hooks **versioned +
ter-install otomatis** untuk semua orang.

## 2. Tujuan

**Satu tool git hooks yang seragam untuk tim FE dan BE.**

- Seragam = wajib (bukan sekadar nice-to-have). Semua engineer pakai tool & cara yang sama.
- Konsekuensinya: tool harus bisa jalan mulus di project JS **dan** project Go.

## 3. Batasan mati (hard constraint)

> **Project Golang tidak punya kebutuhan untuk mengimplementasikan Husky, karena
> Husky berjalan di atas JavaScript yang mengharuskan install Node — sesuatu yang
> tidak dibutuhkan sama sekali oleh project Go.**

Dengan kata lain: memasang Husky di repo Go berarti memaksa masuk **Node** (runtime
JavaScript) hanya demi git hooks — padahal project Go tidak butuh Node untuk apa pun.
Ini beban ketergantungan yang tidak perlu, dan itulah batasan intinya.

### Koreksi penting (hasil inspeksi repo backend Go)

Asumsi awal berbunyi *"BE sama sekali tidak install Node"*. Setelah repo BE
diperiksa langsung, asumsi ini **dikoreksi** demi kejujuran:

- Repo **murni Go**, tidak ada `package.json`. ✅ (mendukung arah bebas-Node)
- **TAPI** `Makefile` target `server` masih memakai **`nodemon`** — dan `nodemon`
  adalah tool **Node** (perlu npm). Jadi jejak Node masih ada untuk live-reload dev.
- Di saat yang sama repo punya `.air.toml` — config **Air**, tool live-reload
  **native Go** (setara nodemon, tanpa Node).

**Argumen yang terkoreksi (lebih akurat & lebih kuat):**
Batasan sebenarnya bukan *"BE tidak punya Node"*, melainkan
***"BE sedang bergerak menjauh dari ketergantungan Node — memakai Air, bukan nodemon"***.

- Memilih **Lefthook** (bebas Node) → **konsisten** dengan arah tim itu.
- Memilih **Husky** (butuh Node) → **melawan** arah yang sudah diambil tim.

> Catatan proses: temuan `nodemon` tidak disembunyikan demi mempertahankan
> narasi "tanpa Node". Argumen dikoreksi agar tetap jujur — dan hasilnya justru
> lebih kuat, bukan lebih lemah.
>
> _Terbuka (perlu konfirmasi): apakah `nodemon` di Makefile masih dipakai aktif,
> atau peninggalan lama yang akan diganti Air? Jawabannya tidak mengubah keputusan,
> hanya menegaskan seberapa jauh tim sudah bergerak menjauh dari Node._

### Sisi FE (hasil inspeksi repo frontend JS)

Berbeda dari BE, sisi FE **sudah punya setup hooks yang berjalan** — jadi ini
**bukan greenfield**, ada asimetri yang harus diakui:

- Memakai **Husky v9.1.7** (di `devDependencies`).
- Ada hook aktif `.husky/pre-push` yang menjalankan `pnpm syncpack list-mismatches`
  (cek konsistensi versi dependency antar workspace).
- Pakai **pnpm** → indikasi monorepo/workspace.

**Implikasi ke keputusan (asimetri):**

| Sisi | Kondisi hooks | Biaya bila pindah ke Lefthook |
|------|---------------|-------------------------------|
| BE (Go) | Greenfield (belum ada) | Nol migrasi — tinggal pasang |
| FE (JS) | Husky aktif (1 hook `pre-push`) | Migrasi 1 hook + adaptasi tim FE |

Artinya "menyeragamkan ke Lefthook" **tidak gratis di sisi FE**: harus memigrasi
Husky yang sudah bekerja. Namun biayanya **kecil** — hanya 1 hook `pre-push`, dan
perintahnya (`pnpm syncpack ...`) tetap bisa dijalankan Lefthook apa adanya:

```yaml
# lefthook.yml (FE) — ekuivalen dari .husky/pre-push
pre-push:
  commands:
    syncpack:
      run: pnpm syncpack list-mismatches
```

> Catatan jujur: arah tetap ke Lefthook, tapi klaim "murah dibalik" kini lebih
> presisi — **murah untuk BE, sedikit ada biaya untuk FE.** Bukan nol mutlak.

## 4. Fakta kunci tiap kandidat

Kerangka menuntut mempertimbangkan **2–4 kandidat**, bukan hanya dua yang paling
populer. Berikut ruang kandidat yang lebih lengkap:

| Kandidat | Ketergantungan | Jalan di Go tanpa Node? | Catatan |
|----------|----------------|:-----------------------:|---------|
| **Husky** | Node/npm | ❌ | Standar JS, tapi maksa Node ke BE |
| **Lefthook** | Binary Go, language-agnostic | ✅ | Config terpusat, paralel, built-in filter |
| **pre-commit** (pre-commit.com) | Python | ✅* | Standar polyglot; tapi mensyaratkan **Python** di semua mesin |
| **simple-git-hooks** | Node/npm | ❌ | Minimalis, tapi gugur alasan sama dgn Husky |
| **Native `core.hooksPath` + script** | Tidak ada (git murni) | ✅ | Paling "boring"; tapi tanpa fitur (paralel, filter staged, auto-install) |

<sub>*pre-commit bebas-Node, tetapi memindahkan ketergantungan dari Node ke Python.</sub>

### Evaluasi singkat kandidat tambahan

- **pre-commit (pre-commit.com)** — kandidat polyglot paling serius & sangat populer
  di dunia Go/Python. **Ditolak** karena menukar satu ketergantungan runtime dengan
  yang lain: bebas Node, tapi **wajib Python** terpasang di mesin FE maupun BE.
  Tidak menyelesaikan masalah inti ("jangan paksa runtime asing"), hanya memindahnya.
  Lefthook (binary tunggal, tanpa runtime) lebih bersih.
- **simple-git-hooks** — **ditolak**, gugur dengan alasan sama seperti Husky:
  berbasis Node, melanggar arah BE menjauh dari Node.
- **Native `core.hooksPath` + Makefile** — **ditolak untuk kebutuhan ini.** Paling
  bebas ketergantungan, tapi kehilangan justru yang kita cari: auto-install saat clone,
  filter file staged, eksekusi paralel, dan config yang seragam-terpusat. Untuk tim
  dua-stack, biaya menulis & merawat script manual > manfaat "tanpa tool".

## 5. Perbandingan menyeluruh: Husky vs Lefthook

Meski Husky sudah gugur di batasan mati (bagian 3), perbandingan lengkap tetap
didokumentasikan agar keputusan transparan dan tahan pertanyaan "sudah dibandingkan
apa saja?".

### 5.1 Husky — positif & negatif

**➕ Positif**
- **Paling populer di ekosistem JS** — standar de-facto, download terbanyak.
- **Sangat familiar** untuk developer JavaScript — tidak ada konsep baru.
- **Ekosistem & tutorial melimpah** — hampir semua tool JS punya panduan integrasi Husky.
- **v9 sangat ringan** — footprint kecil, setup singkat (dulu sempat berat di v4).
- **Konvensi jelas** — satu file shell per hook di folder `.husky/`, gampang dibaca satu per satu.

**➖ Negatif**
- **Wajib Node/npm** — mematikan untuk repo non-JS (mis. backend Go). *(deal-breaker di kasus ini)*
- **Tidak ada eksekusi paralel** — hook berjalan berurutan → lebih lambat saat banyak tugas.
- **Tidak ada filter staged bawaan** — perlu tool terpisah (**lint-staged**) untuk itu.
- **Konfigurasi tersebar** — hook di `.husky/`, lint-staged di `package.json`/file lain.
- **Sering breaking changes antar versi mayor** (v4 → v7 → v9 beda cukup jauh).
- **Bukan language-agnostic** — sulit menyeragamkan lintas stack.

### 5.2 Lefthook — positif & negatif

**➕ Positif**
- **Language-agnostic** — binary tunggal (Go), tidak butuh runtime asing. Jalan di Go, JS, Python, PHP, dll.
- **Eksekusi paralel bawaan** — `parallel: true` → pre-commit jauh lebih cepat di repo besar/monorepo.
- **Filter staged & selektif built-in** — `glob`, `{staged_files}`, `tags`, `skip`, `only` tanpa tool tambahan.
- **Config terpusat** — semua di satu `lefthook.yml`, mudah dibaca & dirawat.
- **Cocok monorepo & polyglot** — satu file bisa mengurus hook Go DAN JS sekaligus.
- **Config relatif stabil** — struktur YAML tidak sering berubah drastis.
- **Skip darurat mudah** — `LEFTHOOK=0 git ...` atau per-command `skip`.

**➖ Negatif**
- **Kurang populer** dibanding Husky — komunitas & contoh lebih sedikit (walau dokumentasi resmi bagus).
- **Ada kurva belajar** — tim harus paham struktur YAML-nya (tidak sulit, tapi konsep baru).
- **Instalasi binary per-platform** — perlu perhatian ekstra di sebagian setup CI/OS (Windows).
- **Manfaat unggulan bisa tak terasa** untuk repo kecil & murni JS dengan hook sederhana —
  di kasus itu Husky sudah cukup.

### 5.3 Perbandingan sisi-per-sisi

| Dimensi | Husky | Lefthook | Pemenang (konteks kita) |
|---------|-------|----------|:-----------------------:|
| Ketergantungan runtime | Node/npm (wajib) | Binary tunggal, tanpa runtime asing | **Lefthook** |
| Dukungan bahasa | JS-sentris | Language-agnostic (Go, JS, dll) | **Lefthook** |
| Cocok untuk backend Go | ❌ (maksa Node) | ✅ | **Lefthook** |
| Menyeragamkan lintas stack | ❌ sulit | ✅ satu tool untuk FE+BE | **Lefthook** |
| Eksekusi paralel | ❌ berurutan | ✅ bawaan | **Lefthook** |
| Filter staged files | Perlu lint-staged | Built-in (`glob`/`{staged_files}`) | **Lefthook** |
| Lokasi konfigurasi | Tersebar (`.husky/` + config lain) | Terpusat (`lefthook.yml`) | **Lefthook** |
| Skip darurat | `--no-verify` | `--no-verify` / `LEFTHOOK=0` / `skip` | Seri (Lefthook sedikit lebih fleksibel) |
| Dukungan monorepo | Terbatas | Kuat | **Lefthook** |
| Popularitas / ekosistem | Sangat besar | Lebih kecil | **Husky** |
| Familiaritas tim JS | Tinggi | Menengah (perlu belajar) | **Husky** |
| Volume tutorial/contoh | Melimpah | Cukup (dok resmi bagus) | **Husky** |
| Kematangan / usia | Lebih tua & teruji luas | Matang, adopsi lebih muda | Seri |
| Stabilitas antar versi | Sering berubah antar mayor | Relatif stabil | **Lefthook** |
| Cross-platform (Windows) | Baik | Baik (perlu binary per-OS) | Seri |
| Kurva belajar | Rendah (bagi tim JS) | Sedang | **Husky** |
| Biaya migrasi di repo ini | FE sudah pakai (nol) | FE perlu migrasi 1 hook | **Husky** |

**Rekap skor kontekstual:** Lefthook unggul pada dimensi-dimensi yang **menentukan tujuan
kita** (runtime-agnostic, seragam lintas stack, Go-friendly, paralel, config terpusat).
Husky unggul pada dimensi **kenyamanan ekosistem JS** (popularitas, familiaritas, tutorial,
biaya migrasi FE) — nyata, tapi tidak menyentuh syarat wajib.

### 5.4 Kapabilitas eksklusif (fitur yang hanya ada di salah satu)

Bukan sekadar "lebih cepat/lebih lambat", tapi **hal yang benar-benar bisa di satu
tool dan tidak di tool lain** (secara native, tanpa tool tambahan).

#### 5.4.1 Bisa di Lefthook, TIDAK di Husky (native)

| Kapabilitas | Penjelasan |
|-------------|------------|
| **Eksekusi paralel** (`parallel: true`) | Lint + format + typecheck jalan bersamaan. Husky selalu berurutan. |
| **Filter staged files bawaan** (`glob`, `{staged_files}`, `{push_files}`, `{all_files}`) | Husky butuh **lint-staged** terpisah untuk ini. |
| **`stage_fixed: true`** | Otomatis `git add` file yang diperbaiki formatter/linter. Husky tidak punya. |
| **Skip berbasis kondisi git** (`skip`/`only` saat merge, rebase, branch tertentu) | Husky harus ditulis manual di shell. |
| **`interactive: true`** | Untuk tool yang butuh input (commitizen dsb). |
| **`remotes`** | Sentralisasi config hook di repo bersama, dipakai lintas project. |
| **`lefthook-local.yml`** | Override per-developer, di luar version control. |
| **`tags` / `exclude_tags` / `priority` / `root`** | Kelompokkan, urutkan, jalankan selektif; `root` untuk sub-folder (monorepo). |
| **Language-agnostic** (binary tanpa Node) | Husky wajib Node. |

#### 5.4.2 Bisa di Husky, TIDAK (atau lebih lemah) di Lefthook

| Kapabilitas | Penjelasan |
|-------------|------------|
| **Auto-install otomatis via `npm install`** | Husky aktif otomatis lewat script `prepare` npm — nol langkah bagi kontributor JS baru. Lefthook perlu `lefthook install` eksplisit (di FE via `prepare`, di **Go tidak ada** mekanisme setara → andalkan Makefile). *(Ini titik risiko yang diangkat di [Tahap 3](tahap-3-riset-dangkal.md).)* |
| **Shell murni tanpa skema** | Tiap hook = 1 file shell bebas, tanpa YAML yang harus dipelajari. Maksimal fleksibel & familiar bagi tim JS. (Lefthook tetap bisa shell arbitrer via `run:`/`scripts`, tapi dalam struktur YAML.) |
| **Kedalaman ekosistem npm** | "Just works" dengan ESLint/Prettier/commitlint; tutorial melimpah. (Sifat ekosistem, bukan fitur teknis.) |

#### 5.4.3 Catatan jujur atas asimetri ini

Perhatikan: daftar "Lefthook bisa, Husky tidak" jauh lebih panjang dan berupa
**fitur teknis**; sedangkan "Husky bisa, Lefthook tidak" pendek dan sebagian besar
soal **kemulusan/ekosistem**, bukan kapabilitas. Alasannya: Husky itu *thin wrapper*
shell — nyaris semua "bisa" lewat shell, tapi tanpa struktur bawaan.

Artinya secara kapabilitas, **Lefthook praktis adalah superset dari Husky**, dengan
satu pengecualian yang berarti: **auto-install `npm install` yang mulus** (dan itu pun
ada mitigasinya). Ini memperkuat, bukan mengubah, keputusan di bawah.

### 5.5 Decision (berdasarkan perbandingan)

> **LEFTHOOK.**
>
> Husky menang pada popularitas, familiaritas, dan biaya migrasi FE yang lebih rendah —
> tapi semua keunggulannya berada di ranah "kenyamanan", bukan "syarat wajib".
> Sementara Lefthook menang telak pada dimensi yang **mendefinisikan tujuan proyek**:
> satu tool seragam yang jalan di backend Go **tanpa memaksa Node** maupun runtime asing.
>
> Karena tujuan (seragam FE+BE) bertumpu pada dimensi yang dimenangi Lefthook, dan
> kelemahan Lefthook (belajar YAML, migrasi 1 hook FE) berbiaya kecil & sekali bayar,
> **Lefthook adalah pilihan yang benar** untuk konteks ini.

## 6. Analisis keputusan

```
Tujuan       : satu tool git hooks yang SERAGAM untuk FE + BE
Batasan      : project Go tidak butuh Node — jangan paksa install Node demi hooks
Fakta        : Husky berjalan di atas JS, jadi WAJIB Node untuk hidup
────────────────────────────────────────────────────────────
Kesimpulan   : Husky memaksa Node masuk ke project Go (ketergantungan tak perlu)
               → gugur; Lefthook satu-satunya kandidat yang memenuhi syarat
```

**Poin penting:** Lefthook menang **bukan** karena lebih canggih (paralel, benchmark, dsb),
tapi karena **Husky tidak memenuhi syarat wajib**. Begitu ada batasan mati, perbandingan
fitur menjadi tidak relevan — tidak perlu benchmark tool yang memang tidak bisa dipakai
di setengah tim.

## 7. Uji kejujuran (anti buru-buru)

Dua pertanyaan untuk memastikan batasannya beneran mati, bukan sekadar preferensi:

1. **"BE menjauh dari Node" — arah nyata atau sekadar preferensi?**
   → Nyata: repo sudah menyiapkan `.air.toml` (Air, native Go) untuk menggantikan
   `nodemon` (Node). Prinsipnya jelas: jangan tambah ketergantungan Node baru.
   Menambah Husky = melawan arah ini. Batasan **sah**. ✅
2. **"Seragam" — wajib atau nice-to-have?**
   → Wajib. Maka satu tool, dan tool itu harus jalan tanpa Node → **Lefthook**. ✅

Kedua jalur mengarah ke kesimpulan yang sama.

> Nuansa jujur: karena jejak `nodemon` masih ada, ini bukan batasan "mati keras"
> (Node mustahil), melainkan **batasan arah** (Node tidak diinginkan & sedang
> ditinggalkan). Untuk keputusan pintu-dua-arah seperti ini, itu sudah lebih dari
> cukup untuk mengunci arah.

## 8. Sifat keputusan

Ganti git hooks manager adalah **keputusan pintu-dua-arah** (mudah & murah dibalik).
Konsekuensi: **tidak perlu over-research.** Tahap 0 sudah mengunci arah dengan kuat,
jadi tidak butuh PoC berminggu-minggu — cukup PoC kecil untuk membuktikan "beneran
jalan mulus di Go dan JS", lalu jalan.

## 9. Keputusan Tahap 0

> **Arah sementara: LEFTHOOK.**
>
> Alasan utama: satu-satunya tool yang memenuhi syarat "seragam FE + BE tanpa
> memaksa Node masuk ke tim Go".

> ℹ️ **Update:** ini keputusan *provisional* di Tahap 0 (di atas kertas). Setelah
> PoC nyata, keputusan **dikonfirmasi FINAL** → lihat [Tahap 6](tahap-6-keputusan-final.md)
> & [ADR-001 (Tahap 7)](tahap-7-adr.md). Kata "sementara" di dokumen ini mencerminkan
> status saat Tahap 0, sengaja dipertahankan sebagai jejak proses.

## 10. Kandidat yang dipertimbangkan & ditolak

| Kandidat | Status | Alasan |
|----------|--------|--------|
| Husky | ❌ Ditolak | Membutuhkan Node; melanggar arah BE menjauh dari Node |
| simple-git-hooks | ❌ Ditolak | Berbasis Node — gugur alasan sama dgn Husky |
| pre-commit (pre-commit.com) | ❌ Ditolak | Bebas Node tapi mensyaratkan Python di semua mesin; hanya memindah ketergantungan |
| Native `core.hooksPath` + script | ❌ Ditolak | Kehilangan auto-install, filter staged, paralel, config terpusat — biaya rawat manual tinggi |
| Git hooks native (`.git/hooks/`) | ❌ Ditolak | Tidak versioned, tidak konsisten antar anggota tim |
| Tetap tanpa hooks manager (do nothing) | ❌ Ditolak | Tujuan awal justru menstandarkan hooks lintas tim |
| **Lefthook** | ✅ Dipilih (sementara) | Binary tunggal tanpa runtime asing, jalan di Go & JS, config terpusat + paralel |

## 11. Hal yang belum dipastikan (diverifikasi di PoC / tahap lanjut)

Dicatat terbuka supaya tidak terkesan "sudah pasti aman":

- **OS tim** — Lefthook mengunduh binary per-platform. Kalau ada dev **Windows**,
  pastikan instalasi & eksekusi hook mulus di PoC (belum diverifikasi).
- **Hubungan dengan CI** — BE & FE sudah punya pipeline (`.github/workflows/`).
  Perlu ditegaskan: hooks lokal itu **pelengkap cepat** (fail lebih awal di lokal),
  **bukan pengganti** cek CI. Hindari duplikasi berlebih yang bikin commit lambat.
- **Status `nodemon` di BE** — masih aktif atau peninggalan (lihat bagian 3).
- **Adaptasi tim FE** — memindahkan dari Husky yang sudah jalan butuh komunikasi,
  bukan sekadar ganti file.

## 12. Langkah berikutnya

- **Tahap 1** — rumuskan yang masih perlu dibuktikan: "Lefthook jalan mulus di repo Go
  DAN repo JS dengan config yang bisa dirawat", atau
- **PoC minimal** — karena arah sudah terkunci & keputusan murah dibalik, langsung
  buktikan di praktik: satu config Lefthook untuk skenario JS, satu untuk Go.
