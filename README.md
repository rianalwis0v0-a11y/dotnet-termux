# dotnet-termux

A research project to bring a **native .NET SDK/runtime to 32-bit Android Termux (ARMv7/Bionic)**.

<!-- status --> 
**Status: not working yet.** No Android ARM32 CoreCLR build has been produced or tested. The repository is not currently installable with `pkg install dotnet`.

## Target device

The initial target is Termux on Android with the `armeabi-v7a` userspace ABI (Termux package architecture `arm`). ARMv8-capable hardware does not mean the installed Android userspace is 64-bit.

## Upstream version

The project tracks .NET **11.0.0** / SDK **11.0.100** as its current upstream baseline. This is source-version metadata only; it is not a claim that an Android ARM32 runtime exists.

## Why this needs a real port

The official Linux ARM32 distribution is built for glibc. Android uses Bionic. Changing the ELF interpreter does not convert glibc calls or runtime internals into Bionic-compatible behavior. A working port must build the .NET native host and CoreCLR/JIT against Android's supported ABI and pass tests on an actual device.

## Roadmap

- [x] Correct the old documentation that incorrectly claimed interpreter patching was sufficient.
- [ ] Establish a reproducible .NET 11 source build for Android ARM32/Bionic.
- [ ] Implement or upstream the missing ARM32 Android runtime support.
- [ ] Build hostfxr, hostpolicy, CoreCLR, JIT and SDK components.
- [ ] Run runtime and managed-app tests on real Termux ARM32.
- [ ] Add a proper Termux package recipe and build it with `termux-packages`.
- [ ] Submit the tested recipe to the official Termux package repository.

## Current instructions

Do not use the legacy installer/patch scripts. They are being retired because they could report success without a functioning runtime. See [PATCHING_GUIDE.md](PATCHING_GUIDE.md) for the technical explanation and validation requirements.

## Contributing

A patch is not considered complete merely because it compiles for `linux-arm`. It must target Android/Bionic and pass real-device tests. Never claim runtime support based only on ELF architecture or a successful file extraction.

## Links

- [.NET runtime](https://github.com/dotnet/runtime)
- [.NET release notes](https://github.com/dotnet/core)
- [Termux packages](https://github.com/termux/termux-packages)
- [Termux package creation](https://github.com/termux/termux-packages/wiki/Creating-new-package)
