# .NET version strategy — current status

> **This file replaces the old, unverified .NET 8.0.11 installation plan.** No .NET version is currently installable from this repository on ARM32 Termux.

## Current upstream baseline

As of 2026-12-21:

- Latest .NET release: **11.0.1**
- Latest .NET 11 SDK: **11.0.101**
- Target device ABI: Android `armeabi-v7a` (32-bit ARM)
- Termux package architecture: `arm`
- Android C library: Bionic

The version numbers are the upstream baseline only. They do not mean this repository has built or tested a working Termux runtime.

## What upstream actually publishes

The NuGet package `Microsoft.NETCore.App.Runtime.android-arm` version 11.0.1 exists and contains ARM32 Android CoreCLR/JIT and runtime libraries. The package is an internal runtime implementation pack, not a complete CLI installation.

The package inspection confirmed that it does not contain:

- the `dotnet` muxer executable
- `hostfxr`
- `hostpolicy`

The NuGet probe did not find public `android-arm` host packs or `linux-bionic-arm` runtime/host packs.

## Why .NET 8 is not a shortcut

The old version plan claimed that Linux ARM32 .NET binaries were Termux-compatible and estimated a complete installation size. Those claims were not validated. Linux ARM32 packages target glibc; Termux uses Bionic. An ELF interpreter rewrite is not a libc port.

.NET 8 is also no longer a current supported baseline as of this document date. This project tracks the latest upstream .NET 11 servicing release while investigating the missing Android ARM32 standalone host/build support.

## Version update policy

1. Track the latest servicing release of the selected .NET channel.
2. Pin exact runtime-pack and SDK versions in CI.
3. Inspect official package contents and metadata before assembling a distribution.
4. Rebuild native components against the target Android/Bionic ABI.
5. Test the CLI and managed applications on a real ARM32 Termux device.
6. Publish a Termux package only after those tests pass.

## Status gates

| Component | Evidence | Status |
|---|---|---|
| Android ARM32 runtime pack | NuGet 11.0.1 downloaded and ELF inspected in CI | Available |
| Standalone ARM32 Android host pack | NuGet probe returned HTTP 404 | Not published |
| ARM32 Android CoreCLR source build | Official build guide excludes `arm`; experimental community branch exists | Not validated |
| `dotnet --version` on Termux ARM32 | Not tested successfully | Blocked |
| Managed console app on Termux ARM32 | Not tested successfully | Blocked |
| Termux package recipe | Must wait for runtime validation | Not started |

## References

- [.NET 11.0.1 release notes](https://github.com/dotnet/core/blob/main/release-notes/11.0/11.0.1/11.0.1.md)
- [Android ARM32 runtime pack](https://www.nuget.org/packages/Microsoft.NETCore.App.Runtime.android-arm)
- [CoreCLR Android build matrix](https://github.com/dotnet/runtime/blob/main/docs/workflow/building/coreclr/android.md)
- [Android Bionic NativeAOT documentation](https://github.com/dotnet/runtime/blob/main/src/coreclr/nativeaot/docs/android-bionic.md)
