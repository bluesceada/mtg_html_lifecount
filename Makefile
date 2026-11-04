SHELL := /bin/sh

PORT ?= 8000
VERSION ?= 1.0.2
GRADLE_VERSION ?= 8.5
GRADLE ?= ./.tools/gradle-$(GRADLE_VERSION)/bin/gradle
ADB ?= adb
APK := android/app/build/outputs/apk/debug/MTG-Life-Counter-v$(VERSION).apk
DEBUG_APK := android/app/build/outputs/apk/debug/app-debug.apk
PKG ?= com.example.mtglifecounter
JAVA_HOME = /usr/lib/jvm/java-21-openjdk-amd64
# need it for gradle to run properly
export JAVA_HOME

.PHONY: help setup env server apk install-apk launch clean

help:
	@printf '%s\n' \
		'make setup        Create Python/Node/Gradle tools locally' \
		'make env          Alias for make setup' \
		'make server       Start the LAN web server on PORT=$(PORT)' \
		'make apk          Build the Android localhost-server APK' \
		'make install-apk  Install the debug APK through adb' \
		'make launch       Build, install, and launch the app' \
		'make clean        Remove generated Android build output'

setup:
	./setup-env.sh

env: setup

server:
	./serve.sh $(PORT)

android/local.properties:
	@if [ -f android/local.properties.example ]; then \
		cp android/local.properties.example $@; \
		printf '%s\n' '\033[1;33mWARNING:\033[0m android/local.properties was missing. Copied from android/local.properties.example.' >&2; \
	fi

$(APK): setup android/local.properties
	@[ -x "$(GRADLE)" ] || { printf '%s\n' 'Gradle setup failed or Android SDK is missing.' >&2; exit 1; }
	$(GRADLE) -p android -PappVersion=$(VERSION) assembleDebug
	mkdir -p $$(dirname "$(APK)")
	cp "$(DEBUG_APK)" "$(APK)"
	printf 'APK: %s\n' "$(APK)"

apk: $(APK)

install-apk: $(APK)
	@$(ADB) get-state >/dev/null 2>&1 || { printf '%s\n' 'No adb device found. Enable USB debugging and connect the reader.' >&2; exit 1; }
	$(ADB) install -r $(APK)

launch: install-apk
	@$(ADB) get-state >/dev/null 2>&1 || { printf '%s\n' 'No adb device found.' >&2; exit 1; }
	$(ADB) shell am start -n $(PKG)/.MainActivity

clean:
	$(GRADLE) -p android clean
