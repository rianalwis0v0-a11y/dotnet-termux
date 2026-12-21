# ARM32 runtime-pack investigation (December 2026)

## Device target

The target is a 32-bit Android userspace: Termux reports architecture `arm`, Android reports `armeabi-v7a`, and the kernel reports `armv8l`. This is Android/Bionic, not GNU/Linux/glibc.

## Current upstream baseline

The latest .NET 11 servicing release is **11.0.1**, with SDK **11.0.101**. This is the project's source-version baseline, not a claim that a Termux ARM32 distribution exists.

## Confirmed upstream package

The official NuGet package `Microsoft.NETCore.App.Runtime.android-arm` exists. CI has now downloaded and inspected the stable `11.0.1` package successfully.

The inspected RC package contains real 32-bit ARM ELF shared libraries, including:

- `libcoreclr.so`
- `libclrjit.so`
- `libSystem.Native.so`
- `libSystem.Globalization.Native.so`
- `libSystem.IO.Compression.Native.so`
- `libSystem.Security.Cryptography.Native.Android.so`
- diagnostic libraries `libmscordaccore.so` and `libmscordbi.so`

The inspected ELF files report ELF32, ARM/EABI5. Their dynamic dependencies include Android libraries such as `liblog.so`, plus `libc.so`, `libdl.so`, and `libm.so`. This is evidence that these libraries target Android's native environment, but it is **not** evidence that the pack alone can launch a standalone CLI.

The package metadata calls it an internal implementation package not meant for direct consumption. The inspected package contains no standalone `dotnet` executable, `hostfxr`, or `hostpolicy`. It is a runtime pack, not a complete installation.

## Confirmed upstream blockers

The official CoreCLR-on-Android build guide currently lists only **x64** and **arm64** as supported Android target architectures; **arm** is explicitly unsupported. The .NET 11 MAUI documentation still lists the Android ARM32 ABI for app deployment, but that does not mean the standalone CoreCLR build, host stack, or CLI is supported for ARM32. The upstream tracking issue says remaining Android work moved to .NET 12. A community branch (`filipnavara/runtime:android32`) contains an experimental 32-bit build-enablement patch set from early 2025; it was reported to build, but its author explicitly said the binaries were not tested. It is thousands of commits behind the .NET 11 source and is only a porting reference—not a usable drop-in patch.

The NuGet probe also found no published packages named:

- `Microsoft.NETCore.App.Host.android-arm`
- `Microsoft.NETCore.App.Runtime.linux-bionic-arm`
- `Microsoft.NETCore.App.Host.linux-bionic-arm`

The probe did find `Microsoft.NETCore.App.Runtime.android-arm`. This confirms the gap is not solved by simply downloading a matching public ARM32 host pack.

The separate NativeAOT/Bionic documentation describes command-line executables for `linux-bionic-arm64` and `linux-bionic-x64`; it does not document an ARM32 Bionic RID. That route is not currently a supported ARM32 workaround.

## Important distinction: Linux ARM versus Bionic

NuGet publishes `Microsoft.NETCore.App.Runtime.linux-arm` and `Microsoft.NETCore.App.Host.linux-arm`, but these are Linux ARM assets and must not be assumed to run on Android/Bionic. Changing an ELF interpreter does not port glibc APIs or runtime behavior to Bionic.

## Reproduce the inspection

On Termux or Linux, install:

```sh
pkg install curl unzip coreutils binutils file
bash tools/inspect-android-arm-runtime-pack.sh
```

The script downloads the pinned stable NuGet package, calculates a local SHA-512 digest, extracts it, lists files, and reports ELF metadata. It does not install or execute the runtime.

Override the package version with:

```sh
DOTNET_RUNTIME_PACK_VERSION=11.0.1 bash tools/inspect-android-arm-runtime-pack.sh
```

## Engineering decision and next steps

A real Termux CLI still requires a supported or newly implemented ARM32 Android CoreCLR build, plus compatible `hostfxr`, `hostpolicy`, and a `dotnet` muxer. The current upstream Android build matrix explicitly excludes ARM32, so this is an upstream porting task—not just package assembly.

1. Audit the historical ARM32 bring-up patch set and rebase only the necessary changes onto the .NET 11.0.1 runtime source; verify every patch against the current source before using it.
2. Build CoreCLR/JIT and corehost components against the Android NDK for `armeabi-v7a`; do not reuse glibc `linux-arm` binaries.
3. Add a native host that launches a minimal managed console application without requiring an APK/JNI startup path.
4. Run runtime, GC, threading, file/network I/O, and managed-app tests on the actual ARM32 Termux device.
5. Only after the real-device tests pass, create a Termux package recipe and test `pkg install dotnet`.

Do not add an installable package recipe until the runtime and CLI work on the target device.

## References

- [.NET 11.0.1 release notes](https://github.com/dotnet/core/blob/main/release-notes/11.0/11.0.1/11.0.1.md)
- [Android ARM runtime pack](https://www.nuget.org/packages/Microsoft.NETCore.App.Runtime.android-arm)
- [CoreCLR Android build guide and supported architecture matrix](https://github.com/dotnet/runtime/blob/main/docs/workflow/building/coreclr/android.md)
- [NativeAOT with Android Bionic](https://github.com/dotnet/runtime/blob/main/src/coreclr/nativeaot/docs/android-bionic.md)
- [Termux package recipe requirements](https://github.com/termux/termux-packages/wiki/Creating-new-package)
