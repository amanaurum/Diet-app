#!/bin/bash
set -e

FLUTTER_VERSION="${FLUTTER_VERSION:-3.29.3}"
FLUTTER_DIR="$HOME/flutter"

# Install Flutter if not cached
if [ ! -d "$FLUTTER_DIR" ]; then
  echo "→ Installing Flutter $FLUTTER_VERSION..."
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

echo "→ Flutter version: $(flutter --version --machine | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['frameworkVersion'])")"

flutter config --enable-web
flutter pub get
flutter build web --release --no-tree-shake-icons

echo "✓ Build complete → build/web/"
