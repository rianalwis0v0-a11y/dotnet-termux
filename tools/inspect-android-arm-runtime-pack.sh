#!/data/data/com.termux/files/usr/bin/bash
# Inspect Microsoft's Android ARM32 runtime pack without installing it.
# Run on Termux or a Linux host with curl, unzip, sha512sum, readelf, file.
set -euo pipefail

VERSION="${DOTNET_VERSION:-11.0.0}"
PACKAGE="microsoft.netcore.app.runtime.android-arm"
LOWER_PACKAGE="${PACKAGE,,}"
BASE="https://api.nuget.org/v3-flatcontainer/${LOWER_PACKAGE}/${VERSION}"
OUT="${1:-$PWD/runtime-pack-inspection}"
mkdir -p "$OUT"
ARCHIVE="$OUT/${LOWER_PACKAGE}.${VERSION}.nupkg"

for tool in curl unzip openssl base64 readelf file; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'Missing tool: %s\n' "$tool" >&2
    exit 2
  }
done

printf 'Fetching %s %s metadata...\n' "$PACKAGE" "$VERSION"
curl --fail --location --retry 3 "$BASE/${LOWER_PACKAGE}.${VERSION}.nupkg" -o "$ARCHIVE"
curl --fail --location --retry 3 "$BASE/${LOWER_PACKAGE}.${VERSION}.nupkg.sha512" -o "$ARCHIVE.sha512"

EXPECTED="$(tr -d '\r\n ' < "$ARCHIVE.sha512")"
ACTUAL="$(openssl dgst -sha512 -binary "$ARCHIVE" | base64 | tr -d '\r\n')"
if [[ "$EXPECTED" != "$ACTUAL" ]]; then
  printf 'ERROR: NuGet SHA-512 mismatch\nExpected: %s\nActual:   %s\n' "$EXPECTED" "$ACTUAL" >&2
  exit 1
fi
printf 'NuGet SHA-512 verified.\n'

mkdir -p "$OUT/unpacked"
unzip -oq "$ARCHIVE" -d "$OUT/unpacked"
NUSPEC="$(find "$OUT/unpacked" -maxdepth 1 -type f -name '*.nuspec' -print -quit)"
if [[ -z "$NUSPEC" ]]; then
  printf 'ERROR: NuGet package archive contains no .nuspec metadata file\n' >&2
  exit 1
fi
cp "$NUSPEC" "$OUT/package.nuspec"
find "$OUT/unpacked" -type f -print | sort > "$OUT/file-list.txt"

{
  printf 'Package: %s %s\n' "$PACKAGE" "$VERSION"
  printf 'Archive: %s\n\n' "$ARCHIVE"
  printf '%s\n' '=== Native ELF files ==='
  while IFS= read -r candidate; do
    if file "$candidate" | grep -q 'ELF'; then
      printf '\n--- %s ---\n' "${candidate#"$OUT/unpacked/"}"
      file "$candidate"
      readelf -h "$candidate" 2>/dev/null | grep -E 'Class:|Data:|Machine:|Flags:' || true
      readelf -l "$candidate" 2>/dev/null | grep -E 'Requesting program interpreter|INTERP' || true
      readelf -d "$candidate" 2>/dev/null | grep -E 'NEEDED|SONAME' || true
    fi
  done < "$OUT/file-list.txt"
} | tee "$OUT/elf-report.txt"

printf '\nInspection complete. No files were installed.\n'
printf 'Report: %s\n' "$OUT/elf-report.txt"
printf 'File list: %s\n' "$OUT/file-list.txt"
