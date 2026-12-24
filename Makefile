CONFIG_HOME := $(or $(XDG_CONFIG_HOME),$(HOME)/.config)
CONFIG_FILES := mise/config.toml mise/conf.d/zsh.toml zsh/config.zsh

.PHONY: setup
setup:
	@command -v mise >/dev/null || { echo "Сначала установите mise" >&2; exit 1; }
	@set -e; for file in $(CONFIG_FILES); do \
		src="$(CURDIR)/home/.config/$$file"; \
		dst="$(CONFIG_HOME)/$$file"; \
		mkdir -p "$$(dirname "$$dst")"; \
		if ! [ "$$dst" -ef "$$src" ]; then ln -s "$$src" "$$dst"; fi; \
	done
	mise bootstrap
