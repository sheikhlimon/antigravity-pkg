# Makefile for antigravity package management

.PHONY: check-update update build install clean help

help:
	@echo "Available targets:"
	@echo "  check-update  - Check for antigravity updates"
	@echo "  update        - Run full update process (check and update PKGBUILD)"
	@echo "  build         - Build the package"
	@echo "  install       - Build and install the package"
	@echo "  clean         - Clean up build files"

check-update:
	./update_antigravity.sh --check-only

update:
	./update_antigravity.sh

build:
	makepkg -f

install:
	makepkg -si

clean:
	rm -rf src/ pkg/
	rm -f antigravity-*.pkg.tar.zst antigravity-*.pkg.tar.zst.*