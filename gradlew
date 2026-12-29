#!/usr/bin/env sh
# Small wrapper bootstrapper. It avoids bundling the Gradle wrapper JAR.
set -eu
VERSION="8.9"
USER_HOME_DIR="${GRADLE_USER_HOME:-$HOME/.gradle}"
DIST_DIR="$USER_HOME_DIR/paperlite-gradle/gradle-$VERSION"
GRADLE_BIN="$DIST_DIR/bin/gradle"

if command -v gradle >/dev/null 2>&1; then
    SYSTEM_VERSION="$(gradle --version 2>/dev/null | sed -n 's/^Gradle //p' | head -n 1 || true)"
    if [ "$SYSTEM_VERSION" = "$VERSION" ]; then
        exec gradle "$@"
    fi
fi

if [ ! -x "$GRADLE_BIN" ]; then
    mkdir -p "$USER_HOME_DIR/paperlite-gradle"
    ZIP="$USER_HOME_DIR/paperlite-gradle/gradle-$VERSION-bin.zip"
    echo "Gradle $VERSION is not installed. Downloading the official Gradle distribution..."
    if command -v curl >/dev/null 2>&1; then
        curl -fL "https://services.gradle.org/distributions/gradle-$VERSION-bin.zip" -o "$ZIP"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$ZIP" "https://services.gradle.org/distributions/gradle-$VERSION-bin.zip"
    else
        echo "Install Gradle $VERSION or install curl/wget, then retry." >&2
        exit 1
    fi
    command -v unzip >/dev/null 2>&1 || { echo "Please install unzip." >&2; exit 1; }
    unzip -q -o "$ZIP" -d "$USER_HOME_DIR/paperlite-gradle"
fi
exec "$GRADLE_BIN" "$@"
