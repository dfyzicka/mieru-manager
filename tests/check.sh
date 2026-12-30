#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n mieru.sh
for flag in -h --help help; do
    help_text="$(bash mieru.sh "$flag")"
    [[ "$help_text" == *"menu-install"* && "$help_text" == *"ip auto"* ]]
done
python3 -I tests/smoke.py
sha256sum -c SHA256SUMS
