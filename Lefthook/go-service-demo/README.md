# Go Service Demo — repo TERPISAH (tanpa Node)

Backend Golang berdiri sendiri (git repo sendiri), memakai **Lefthook tanpa Node**.
Frontend (web + mobile) ada di repo lain → [`../nx-monorepo-demo`](../nx-monorepo-demo).

## Struktur

```
go-service-demo/            # .git sendiri
├── go.mod, main.go         # service net/http sederhana
├── lefthook.yml            # hooks Go-only
├── .lefthook/commit-msg-conventional.sh   # commit-msg via SHELL (bukan commitlint)
├── Makefile                # `make setup` → lefthook install (tanpa Node)
└── .gitignore
```

## Status demo

- ✅ `lefthook validate` → *All good*
- ✅ Hooks aktif via `make setup` — **tanpa package.json / node_modules**
- ✅ pre-commit memblokir `.go` bermasalah (fmt/vet); commit-msg validasi Conventional Commits

## Cara pakai

```bash
brew install lefthook     # binary Go, tanpa Node
make setup                # pasang hooks (sekali setelah clone)
```

## Kenapa terpisah dari monorepo FE?

Repo Go **tidak butuh Node**. Kalau digabung ke monorepo JS, sisi Go terpaksa ikut
ekosistem npm. Dipisah = tiap repo bersih dengan tooling-nya sendiri, tapi **tool hook-nya
sama** (Lefthook) → aturan & cara kerja seragam lintas tim. Lihat [ADR-001](../tahap-7-adr.md).

## Catatan

Hooks memakai **stand-in** agar bisa didemokan tanpa `go` terpasang. Perintah PRODUKSI
di komentar tiap job: `gofmt -w {staged_files}`, `go vet ./...`, `go test -race ./...`,
`golangci-lint run ./...`.
