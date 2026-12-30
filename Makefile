CONFIG_HOME := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)
CONFIG_FILES := mise/config.toml mise/conf.d/zsh.toml zsh/config.zsh
ifeq ($(shell uname -s),Linux)
CONFIG_FILES += xdg-terminals.list
endif

.PHONY: prepare
prepare:
	@command -v git >/dev/null || { echo "Сначала установи Git" >&2; exit 1; }
	@set -e; for file in $(CONFIG_FILES); do \
		src="$(CURDIR)/home/.config/$$file"; \
		dst="$(CONFIG_HOME)/$$file"; \
		if [ -e "$$dst" ] || [ -L "$$dst" ]; then \
			[ "$$dst" -ef "$$src" ] || { echo "Конфликт с $$dst. Файл оставлен без изменений." >&2; exit 1; }; \
		fi; \
	done
	@set -e; if ! command -v mise >/dev/null; then \
		if command -v apt-get >/dev/null; then \
			command -v extrepo >/dev/null || sudo apt-get install -y extrepo; \
			sudo extrepo enable mise; \
			sudo apt-get update; \
			sudo apt-get install -y mise; \
		elif command -v brew >/dev/null; then \
			brew install mise; \
		else \
			echo "Сначала установи mise" >&2; exit 1; \
		fi; \
	fi
	@set -e; for file in $(CONFIG_FILES); do \
		dst="$(CONFIG_HOME)/$$file"; \
		[ ! -e "$$dst" ] || continue; \
		mkdir -p "$$(dirname "$$dst")"; \
		ln -s "$(CURDIR)/home/.config/$$file" "$$dst"; \
	done
	mise bootstrap
