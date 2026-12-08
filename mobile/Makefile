FLUTTER ?= flutter
ARGS ?=
DART_DEFINE_FILE ?= .env
DART_DEFINE_ARGS = --dart-define-from-file=$(DART_DEFINE_FILE)

.DEFAULT_GOAL := help
.PHONY: all help doctor pub-get run analyze format format-check test \
	build-apk build-apk-release-audit build-appbundle build-ios clean \
	download-assets

all: help

help:
	@echo "Available targets:"
	@echo "  doctor          Check the Flutter development environment"
	@echo "  pub-get         Install project dependencies"
	@echo "  run             Run the app using $(DART_DEFINE_FILE)"
	@echo "  analyze         Run Flutter static analysis"
	@echo "  format          Format Dart source files"
	@echo "  format-check    Check Dart formatting without changing files"
	@echo "  test            Run Flutter tests"
	@echo "  build-apk       Build an Android APK"
	@echo "  build-apk-release-audit Build a release APK and copy it to the audit folder"
	@echo "  build-appbundle Build an Android app bundle"
	@echo "  build-ios       Build the iOS app"
	@echo "  clean           Remove generated build files"
	@echo "  download-assets Download and convert exported Figma images"

doctor:
	$(FLUTTER) doctor

pub-get:
	$(FLUTTER) pub get

run:
	$(FLUTTER) run $(DART_DEFINE_ARGS) $(ARGS)

analyze:
	$(FLUTTER) analyze $(ARGS)

format:
	dart format lib

format-check:
	dart format --output=none --set-exit-if-changed lib

test:
	$(FLUTTER) test $(ARGS)

build-apk:
	$(FLUTTER) build apk $(DART_DEFINE_ARGS) $(ARGS)

build-apk-release-audit:
	$(FLUTTER) build apk --release $(DART_DEFINE_ARGS) $(ARGS) && \
	mkdir -p ../sodalis-security-audit/01-targets && \
	cp build/app/outputs/flutter-apk/app-release.apk ../sodalis-security-audit/01-targets/

build-appbundle:
	$(FLUTTER) build appbundle $(DART_DEFINE_ARGS) $(ARGS)

build-ios:
	$(FLUTTER) build ios $(DART_DEFINE_ARGS) $(ARGS)

clean:
	$(FLUTTER) clean

download-assets:
	bash tool/download_figma_assets.sh

restart:
	$(FLUTTER) clean
	$(FLUTTER) pub get
