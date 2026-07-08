# NX Monorepo Demo — web + mobile (JS/TS) dengan Lefthook

Monorepo frontend: **web (React+Vite)** dan **mobile (Expo RN)** dalam satu repo NX.
Backend **Golang ada di REPO TERPISAH** → [`../go-service-demo`](../go-service-demo).

> Arsitektur: FE (monorepo JS) dan BE (Go) = **dua git repo independen**, masing-masing
> punya Lefthook sendiri. Ini menerapkan [ADR-001](../tahap-7-adr.md): satu jenis tool
> (Lefthook) yang seragam di kedua repo, tanpa memaksa Node ke sisi Go.

## Struktur

```
nx-monorepo-demo/           # .git sendiri
├── nx.json, package.json, pnpm-workspace.yaml, tsconfig.base.json
├── lefthook.yml            # hooks JS/TS-only
├── .lefthook/commit-msg-conventional.sh
└── apps/
    ├── web/                # React + Vite      (@nx/vite)
    └── mobile/             # Expo React Native (@nx/expo)
```

## Status demo

- ✅ `lefthook validate` → *All good*
- ✅ Hooks aktif (`lefthook install`, otomatis via `prepare` saat `pnpm install`)
- ✅ pre-commit memblokir TS ber-`debugger`; commit-msg menolak non-Conventional Commits

## Catatan (jujur)

- `node_modules` **tidak** di-install (sesuai permintaan "tanpa install berat").
  Untuk NX sungguhan: `pnpm install` → `pnpm nx graph` / `pnpm nx serve web`.
- Hooks memakai **stand-in** yang bisa langsung jalan; perintah PRODUKSI ada di
  komentar tiap job (`pnpm nx affected -t lint`, `pnpm prettier --write {staged_files}`).

## Kenapa Go dipisah, bukan digabung di sini?

Karena repo ini murni JS → auto-install mulus via `prepare` npm. Repo Go tidak memakai
Node, jadi lebih bersih berdiri sendiri dengan `make setup` (lihat repo Go). Dua repo,
satu tool (Lefthook), aturan seragam.
