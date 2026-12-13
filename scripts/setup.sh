#!/bin/bash

set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
DEPS_DIR="$ROOT_DIR/deps"

mkdir -p "$DEPS_DIR"

REPOS="
discordia|https://github.com/SinisterRectus/discordia.git
discordia-slash|https://github.com/GitSparTV/discordia-slash.git
discordia-interactions|https://github.com/Bilal2453/discordia-interactions.git
"

echo "Installing dependencies..."

echo "$REPOS" | while IFS='|' read -r name url; do
    # Skip empty lines
    [ -n "$name" ] || continue

    target="$DEPS_DIR/$name"

    if [ -d "$target/.git" ]; then
        echo "[$name] already exists, skipping..."
    else
        echo "[$name] cloning..."
        git clone "$url" "$target"
    fi
done

echo ""
echo "Dependencies installed successfully."
