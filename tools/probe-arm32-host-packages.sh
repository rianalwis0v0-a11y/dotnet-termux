#!/usr/bin/env bash
# Probe whether official ARM32 Android/Bionic host/runtime NuGet packs exist.
set -euo pipefail
VERSION="${DOTNET_PACKAGE_VERSION:-11.0.1}"
OUT="${1:-$PWD/arm32-package-probe.txt}"
PACKAGES=(
  microsoft.netcore.app.host.android-arm
  microsoft.netcore.app.runtime.linux-bionic-arm
  microsoft.netcore.app.host.linux-bionic-arm
  microsoft.netcore.app.runtime.android-arm
)
: > "$OUT"
for package in "${PACKAGES[@]}"; do
  url="https://api.nuget.org/v3-flatcontainer/$package/index.json"
  code="$(curl --silent --show-error --location --output "$OUT.response" --write-out '%{http_code}' "$url" || true)"
  {
    printf '%s HTTP %s\n' "$package" "$code"
    if [[ "$code" == 200 ]]; then
      cat "$OUT.response"
      printf '\n'
    fi
    printf '\n'
  } >> "$OUT"
done
rm -f "$OUT.response"
cat "$OUT"
