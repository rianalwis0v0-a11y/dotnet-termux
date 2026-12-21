#!/usr/bin/env bash
# Safe diagnostics for the target Android ARM32 Termux environment.
# This script does not patch binaries or claim that an ELF interpreter
# rewrite can make glibc binaries compatible with Android/Bionic.
set -u

section() { printf '\n== %s ==\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

section "Kernel and userspace architecture"
uname -a
if have getprop; then
  printf 'Android ABI: '
  getprop ro.product.cpu.abi
  printf 'Android API: '
  getprop ro.build.version.sdk
fi
if have dpkg; then
  printf 'Termux package architecture: '
  dpkg --print-architecture
fi
printf 'TERMUX_PREFIX: %s\n' "${TERMUX_PREFIX:-<unset>}"

section "C library indicators"
if [[ -e /system/lib/libc.so ]]; then
  echo "Android system libc path exists: /system/lib/libc.so"
elif [[ -e /system/lib64/libc.so ]]; then
  echo "Android system libc path exists: /system/lib64/libc.so"
else
  echo "Android system libc path not directly visible at common paths."
fi
if have getprop; then
  echo "Android property service is available."
fi

section "Available inspection tools"
for tool in file readelf ldd patchelf; do
  if have "$tool"; then
    printf '%s: %s\n' "$tool" "$(command -v "$tool")"
  else
    printf '%s: not installed\n' "$tool"
  fi
done

section "Existing dotnet command"
if have dotnet; then
  dotnet_path="$(command -v dotnet)"
  printf 'Path: %s\n' "$dotnet_path"
  if have file; then file "$dotnet_path"; fi
  echo "dotnet --info:"
  dotnet --info 2>&1 || echo "dotnet --info failed."
else
  echo "dotnet is not installed or is not on PATH."
fi

section "Important"
cat <<'EOF'
Android uses Bionic. A Linux/glibc .NET binary does not become a
Bionic-compatible binary by changing its ELF interpreter. This diagnostic
only reports the current environment; it does not validate a .NET port.
EOF
