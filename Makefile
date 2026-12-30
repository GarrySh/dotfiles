CONFIG_HOME := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)
CONFIG_FILES := mise/conf.d/zsh.toml zsh/config.zsh
ifeq ($(shell uname -s),Linux)
CONFIG_FILES += xdg-terminals.list
endif

.PHONY: setup terminal links
setup: CONFIG_FILES += mise/config.toml
setup: links
	mise bootstrap

# Применяем только zsh.toml, без сторонних APT-источников и хуков из config.toml.
terminal: links
	MISE_CONFIG_DIR="$(CONFIG_HOME)/mise/conf.d" \
	MISE_GLOBAL_CONFIG_FILE="$(CONFIG_HOME)/mise/conf.d/zsh.toml" mise bootstrap

links:
	@command -v mise >/dev/null || { echo "Сначала установите mise" >&2; exit 1; }
	@set -e; for file in $(CONFIG_FILES); do \
		src="$(CURDIR)/home/.config/$$file"; \
		dst="$(CONFIG_HOME)/$$file"; \
		mkdir -p "$$(dirname "$$dst")"; \
		if ! [ "$$dst" -ef "$$src" ]; then ln -s "$$src" "$$dst"; fi; \
	done
