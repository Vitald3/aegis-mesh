#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter is not available on PATH." >&2
  exit 1
fi

flutter create \
  --empty \
  --platforms=android,ios,web,macos,windows,linux \
  --project-name aegis_mesh \
  --org dev.aegismesh \
  .

flutter pub get

echo "AEGIS Mesh platform runners are ready."