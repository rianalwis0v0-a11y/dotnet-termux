# ARM32 Termux status: experimental, not working

> **Important:** This repository does not currently contain a working .NET runtime for 32-bit Android/Termux. Do not run the old patching instructions as an installation procedure.

## Why changing the ELF interpreter is not a port

Official Linux ARM32 .NET binaries target glibc-based Linux. Termux runs Android's Bionic C library. Replacing an ELF interpreter string with `patchelf` does not translate glibc APIs, symbol versions, threading behavior, signal handling, filesystem assumptions, or runtime PAL behavior into Bionic. It cannot make a glibc CoreCLR build into an Android build.

The previous scripts could report a successful installation even when `dotnet --version` failed. A file being present, executable, or having an ARM ELF header is not proof that CoreCLR works.

## Current target

- OS: Android 13+ (Termux)
- ABI: `armeabi-v7a` / 32-bit ARM
- libc: Bionic
- Package architecture: Termux `arm`
- Desired interface: `pkg install dotnet`
- Upstream baseline: .NET 11.0.1 / SDK 11.0.101 (latest .NET 11 servicing release as of 2026-12-21)

## Required engineering work

1. Build the .NET host, hostfxr, hostpolicy, CoreCLR and JIT for Android ARM32/Bionic. A Linux `linux-arm` build is not acceptable.
2. Resolve upstream runtime build-system and PAL gaps for Android ARM32. Android ARM64 support does not imply Android ARM32 support.
3. The published .NET 11 Android ARM32 runtime pack contains CoreCLR/JIT and native support libraries, but no standalone `dotnet`, `hostfxr`, or `hostpolicy`. The official CoreCLR-on-Android build guide currently lists x64 and arm64 as supported targets and explicitly excludes ARM32.
4. Build in a reproducible Android NDK/Termux package build environment.
5. Run the resulting binaries on a real ARM32 Android/Termux device.
6. Verify `dotnet --info`, `dotnet --version`, managed execution, GC, threads, file/network I/O, and SDK compilation before calling it usable.
7. Only then submit a package recipe to `termux/termux-packages`.

## Safe diagnostics

These commands inspect the device without pretending to install .NET:

```sh
uname -m
dpkg --print-architecture
getprop ro.product.cpu.abi
getprop ro.build.version.sdk
```

For the target device, expected values include `armv8l`, `arm`, and `armeabi-v7a`. The hardware may be ARMv8-capable while Android exposes only a 32-bit userspace ABI.

## Do not use

- Do not patch a glibc binary's interpreter to `/system/lib/ld-android.so` and call that Bionic compatibility.
- Do not mark a build successful unless the actual runtime executes and passes tests on Android ARM32.
- Do not advertise `linux-arm` as an Android/Termux RID.
- Do not publish a package that merely wraps an incompatible upstream Linux tarball.

## Upstream references

- .NET releases: https://github.com/dotnet/core
- .NET runtime source/build: https://github.com/dotnet/runtime
- CoreCLR Android build matrix: https://github.com/dotnet/runtime/blob/main/docs/workflow/building/coreclr/android.md
- Termux package build system: https://github.com/termux/termux-packages
- Termux package creation guide: https://github.com/termux/termux-packages/wiki/Creating-new-package
