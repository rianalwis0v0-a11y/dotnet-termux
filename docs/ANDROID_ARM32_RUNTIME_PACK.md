# ARM32 runtime-pack investigation (December 2026)

## What the upstream documentation says

.NET 11 supports Android application RIDs including `android-arm` (`armeabi-v7a`). The release publishes a package named `Microsoft.NETCore.App.Runtime.android-arm`. This is a CoreCLR runtime pack and is the first artifact to inspect; do not confuse it with the legacy `Microsoft.NETCore.App.Runtime.Mono.android-arm` package.

However, the standalone CoreCLR Android build guide still lists `arm` as unsupported for building CoreCLR from source (it lists x64 and arm64). Android app packaging support therefore does not prove that a standalone `dotnet` host, hostfxr, hostpolicy, SDK, or Termux CLI is available for ARM32.

## Investigation hypothesis

The Android ARM32 runtime pack may contain a usable ARM32/Bionic CoreCLR runtime library set, but an APK's runtime pack is not a complete command-line installation. We need to inspect the package contents and ELF metadata, then determine whether the host executable and hostfxr/hostpolicy can be built or reused without Android application startup glue.

## First reproducible probe

On Termux or Linux, install the inspection tools and run:

```sh
pkg install curl unzip coreutils binutils file
bash tools/inspect-android-arm-runtime-pack.sh
```

The script downloads the pinned NuGet package, verifies its SHA-512 against NuGet's sidecar, extracts it into a local inspection directory, lists its files, and reports ELF class, machine, interpreter, SONAME, and NEEDED entries. It does not install or execute the runtime.

Set `DOTNET_VERSION` to inspect another release, for example:

```sh
DOTNET_VERSION=11.0.0 bash tools/inspect-android-arm-runtime-pack.sh
```

## Decision gates

1. Confirm the package is the actual `Microsoft.NETCore.App.Runtime.android-arm` CoreCLR pack, not the legacy Mono pack.
2. Confirm native ELF files are 32-bit ARM and linked for Android/Bionic.
3. Identify runtime files (`libcoreclr.so`, `libclrjit.so`, framework libraries) versus Android app startup glue.
4. Determine whether a matching ARM32 `dotnet` apphost, hostfxr, and hostpolicy exist in official NuGet/runtime assets. Do not assume they do.
5. If runtime libraries exist but CLI host components do not, investigate building the host components against Bionic and reusing the supported runtime pack.
6. Execute a minimal managed console app on a real Android ARM32 device before writing a package recipe.

## References

- .NET 11 release package inventory: https://github.com/dotnet/core/blob/main/release-notes/11.0/11.0.0/11.0.0.md
- Android runtime identifiers and ABIs: https://learn.microsoft.com/dotnet/android/building-apps/build-properties
- CoreCLR Android build matrix: https://github.com/dotnet/runtime/blob/main/docs/workflow/building/coreclr/android.md
- Termux package recipe requirements: https://github.com/termux/termux-packages/wiki/Creating-new-package
