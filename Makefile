# --- config ---
SHELL := /bin/bash

NAME := jqurl
VERSION := 0.1.1
PREFIX ?= /usr
BINDIR := $(PREFIX)/bin
LICENSE := LICENSE

TARBALL := $(NAME)-$(VERSION).tar.gz
BUILD   := build
DESTDIR := $(BUILD)/staging

all: dist deb rpm arch

# --- plain source tarball ---
dist: $(TARBALL)

$(TARBALL): jqurl $(LICENSE) README.md
	@rm -rf $(BUILD)/src
	@mkdir -p $(BUILD)/src/$(NAME)-$(VERSION)
	@cp -a jqurl $(LICENSE) README.md $(BUILD)/src/$(NAME)-$(VERSION)/
	@tar -C $(BUILD)/src -czf $(TARBALL) $(NAME)-$(VERSION)
	@echo "Created $(TARBALL)"

# --- .deb (no debhelper; hand-rolled) ---
deb: jqurl
	@rm -rf $(BUILD)/deb
	@mkdir -p $(BUILD)/deb/DEBIAN $(BUILD)/deb$(BINDIR)
	@install -Dm755 jqurl $(BUILD)/deb$(BINDIR)/jqurl
	@printf "Package: $(NAME)\nVersion: $(VERSION)\nSection: utils\nPriority: optional\nArchitecture: all\nDepends: bash, curl, jq\nMaintainer: TheMaakarov <the.maakarov@gmail.com>\nDescription: Tiny wrapper for \"curl … | jq …\"\n jqurl is a small utility that forwards args to curl and jq with sane defaults and proper error handling.\n" > $(BUILD)/deb/DEBIAN/control
	@dpkg-deb --build $(BUILD)/deb $(BUILD)/$(NAME)_$(VERSION)_all.deb
	@echo "Created $(BUILD)/$(NAME)_$(VERSION)_all.deb"

# ---- RPM bits ----
define RPM_SPEC
Name:           $(NAME)
Version:        $(VERSION)
Release:        1%{?dist}
Summary:        Tiny wrapper for 'curl ... | jq ...'
License:        MIT
URL:            https://github.com/TheMaakarov/jqurl
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       bash, curl, jq

%description
jqurl forwards arguments to curl and jq with sensible defaults (JSON Accept header, identity jq program) and proper error handling.

%prep
%setup -q

%install
install -Dm755 jqurl %{buildroot}/usr/bin/jqurl

%files
/usr/bin/jqurl

%changelog
* Thu Nov 06 2025 TheMaakarov <the.maakarov@gmail.com> - $(VERSION)-1
- Initial package
endef
export RPM_SPEC

rpm: jqurl
	@rm -rf $(BUILD)/rpm
	@mkdir -p $(BUILD)/rpm/BUILD $(BUILD)/rpm/RPMS $(BUILD)/rpm/SOURCES $(BUILD)/rpm/SPECS $(BUILD)/rpm/SRPMS
	@cp $(TARBALL) $(BUILD)/rpm/SOURCES/ 2>/dev/null || ( $(MAKE) dist && cp $(TARBALL) $(BUILD)/rpm/SOURCES/ )
	@printf "%s\n" "$$RPM_SPEC" > $(BUILD)/rpm/SPECS/$(NAME).spec
	@rpmbuild --define "_topdir $(PWD)/$(BUILD)/rpm" -ba $(BUILD)/rpm/SPECS/$(NAME).spec
	@echo "RPMS in $(BUILD)/rpm/RPMS"

# --- Arch Linux PKGBUILD tarball ---
arch: jqurl packaging/arch/PKGBUILD
	@rm -rf $(BUILD)/arch
	@mkdir -p $(BUILD)/arch
	@cp jqurl packaging/arch/PKGBUILD $(BUILD)/arch/
	@sed -i "s/^pkgver=.*/pkgver=$(VERSION)/" $(BUILD)/arch/PKGBUILD
	@cd $(BUILD)/arch && tar -czf ../$(NAME)-PKGBUILD-$(VERSION).tar.gz PKGBUILD jqurl
	@echo "Created $(BUILD)/$(NAME)-PKGBUILD-$(VERSION).tar.gz"

clean:
	@rm -rf $(BUILD) $(TARBALL)

.PHONY: all dist deb rpm arch clean
