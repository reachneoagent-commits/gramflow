#!/usr/bin/env bash
# Publish what is on the default branch after an automatic upstream update.
set -euo pipefail
conf=harper-desktop/src-tauri/tauri.conf.json
OLD="$(grep -m1 '"version"' $conf | cut -d'"' -f4)"
NEW="${OLD%.*}.$(( ${OLD##*.} + 1 ))"
sed -i "0,/\"version\": \"$OLD\"/ s//\"version\": \"$NEW\"/" $conf harper-desktop/package.json
sed -i "0,/^version = \"$OLD\"/ s//version = \"$NEW\"/" harper-desktop/src-tauri/Cargo.toml
cargo update --workspace --manifest-path harper-desktop/src-tauri/Cargo.toml
python3 scripts/upstream/sync_versions.py
git commit -qam "Gramflow $NEW (upstream update)"
git push origin HEAD
GH_TOKEN="${DISPATCH_TOKEN:-$GH_TOKEN}" gh workflow run gramflow-release.yml --ref "$(git branch --show-current)"
