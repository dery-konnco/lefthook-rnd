.PHONY: setup hooks-uninstall

setup: ## pasang git hooks (jalankan sekali setelah clone) — TANPA Node
	@command -v lefthook >/dev/null || { echo "lefthook belum ada. Install: brew install lefthook"; exit 1; }
	lefthook install
	chmod +x .lefthook/*.sh
	@echo "✓ git hooks aktif (lefthook, tanpa Node)"

hooks-uninstall:
	lefthook uninstall
