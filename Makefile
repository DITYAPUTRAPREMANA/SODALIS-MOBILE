ARGS ?=
MOBILE_MAKE := $(MAKE) -C mobile

.DEFAULT_GOAL := help
.PHONY: help mobile-help doctor pub-get run analyze format format-check test \
	build-apk build-apk-release-audit build-appbundle build-ios clean \
	download-assets restart admin-install admin-frontend-dev \
	admin-backend-dev admin-frontend-build admin-backend-test

help:
	@echo "Mobile targets (existing shortcuts): doctor, pub-get, run, analyze,"
	@echo "  format, format-check, test, build-apk, build-apk-release-audit,"
	@echo "  build-appbundle, build-ios, clean, download-assets, restart"
	@echo "Admin targets: admin-install, admin-frontend-dev, admin-backend-dev,"
	@echo "  admin-frontend-build, admin-backend-test"

mobile-help:
	$(MOBILE_MAKE) help

doctor pub-get run analyze format format-check test build-apk \
build-apk-release-audit build-appbundle build-ios clean download-assets restart:
	$(MOBILE_MAKE) $@ ARGS="$(ARGS)"

admin-install:
	npm ci --prefix admin
	npm ci --prefix admin/backend

admin-frontend-dev:
	npm --prefix admin run dev

admin-backend-dev:
	npm --prefix admin/backend run dev

admin-frontend-build:
	npm --prefix admin run build

admin-backend-test:
	npm --prefix admin/backend test
