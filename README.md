# dotnet-termux

A research project to bring a **native .NET SDK/runtime to 32-bit Android Termux (ARMv7/Bionic)**.

<!-- status -->
**Status: not working yet.** No standalone Android ARM32 CoreCLR host has been produced or tested. The repository is not currently installable with `pkg install dotnet`.

## Target device

The initial target is Termux on Android with the `armeabi-v7a` userspace ABI (Termux package architecture `arm`). ARMv8-capable hardware does not mean the installed Android userspace is 64-bit.

## Upstream version

The project tracks **.NET 11.0.1** / SDK **11.0.101**, the latest .NET 11 servicing release as of 2026-12-21. This is source-version metadata only; it is not a claim that an Android ARM32 standalone runtime exists.

## Why this needs a real port

The official Linux ARM32 distribution is built for glibc. Android uses Bionic. Changing the ELF interpreter does not convert glibc calls or runtime internals into Bionic-compatible behavior.

The official .NET 11 CoreCLR-on-Android build guide currently lists x64 and arm64 as supported Android targets, and explicitly excludes ARM32. A published Android ARM32 runtime pack exists, but it does not include the standalone host stack needed for a Termux CLI. This project therefore needs an ARM32 Android CoreCLR and host bring-up, not just package assembly.

## Roadmap

- [x] Correct the old documentation that incorrectly claimed interpreter patching was sufficient.
- [x] Inspect the published Android ARM32 runtime pack and probe for matching host packages.
- [ ] Rebase or implement upstream ARM32 Android CoreCLR build support.
- [ ] Build hostfxr, hostpolicy, CoreCLR, JIT and a standalone `dotnet` host for Bionic.
- [ ] Run runtime and managed-app tests on real Termux ARM32.
- [ ] Add a proper Termux package recipe and build it with `termux-packages`.
- [ ] Submit the tested recipe to the official Termux package repository.

## Current instructions

Do not use the legacy installer/patch scripts. They are retired because they could report success without a functioning runtime. See [PATCHING_GUIDE.md](PATCHING_GUIDE.md) and [the runtime-pack investigation](docs/ANDROID_ARM32_RUNTIME_PACK.md).

## Contributing

A patch is not considered complete merely because it compiles for `linux-arm`. It must target Android/Bionic and pass real-device tests. Never claim runtime support based only on ELF architecture or a successful file extraction.

## Links

- [.NET runtime](https://github.com/dotnet/runtime)
- [.NET release notes](https://github.com/dotnet/core)
- [Termux packages](https://github.com/termux/termux-packages)
- [Termux package creation](https://github.com/termux/termux-packages/wiki/Creating-new-package)
