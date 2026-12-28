#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
npm ci --ignore-scripts --no-audit --no-fund
for bios in seabios.bin vgabios.bin; do
    if [[ ! -f $bios ]]; then
        curl -fsSLO "https://raw.githubusercontent.com/copy/v86/02983caf881d0f6b45552d112bf71487185ec33f/bios/$bios"
    fi
done
sha256sum -c bios.sha256
cd ..
node tests/filenames.mjs
