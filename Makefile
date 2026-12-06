HOST ?= nixos
DISK ?= /dev/nvme0n1

MAKEFLAGS += --no-print-directory
NIX_FLAGS := --extra-experimental-features "nix-command flakes"

.PHONY: help rebuild home install rescue install-nixos check lint fmt clean

help:
	@echo "Usage: make <target> [HOST=<host>]"
	@echo "Defaults: HOST=$(HOST), DISK=$(DISK)"
	@echo "Targets: rebuild, home, install, rescue, install-nixos, check, lint, fmt, clean"

rebuild:
	sudo nixos-rebuild switch --flake ".#$(HOST)"

home:
	home-manager switch --flake ".#$(HOST)"

# Partition, format and install onto $(DISK) (asks for confirmation).
install:
	sudo bash ./nixos-setup.sh "$(DISK)" install

# Mount an existing install from $(DISK) and chroot into it.
rescue:
	sudo bash ./nixos-setup.sh "$(DISK)" rescue

install-nixos:
	sudo nixos-install --flake ".#$(HOST)" --no-root-passwd

check:
	nix $(NIX_FLAGS) flake check --all-systems

lint:
	nix $(NIX_FLAGS) run nixpkgs#alejandra -- --check .
	nix $(NIX_FLAGS) run nixpkgs#statix -- check .
	nix $(NIX_FLAGS) run nixpkgs#deadnix -- --fail .

fmt:
	nix $(NIX_FLAGS) fmt .

clean:
	sudo nix-collect-garbage -d
	nix $(NIX_FLAGS) store optimise
