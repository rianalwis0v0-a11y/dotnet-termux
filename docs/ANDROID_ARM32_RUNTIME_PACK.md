# ARM32 runtime-pack investigation (December 2026)

## Device target

The target is a 32-bit Android userspace: Termux reports architecture `arm`, Android reports `armeabi-v7a`, and the kernel reports `armv8l`. This is Android/Bionic, not GNU/Linux/glibc.

## Confirmed upstream package

The official NuGet package `Microsoft.NETCore.App.Runtime.android-arm` exists. The inspection workflow downloaded and unpacked version `11.0.0-rc.3.26522.148` successfully.

The package contains real 32-bit ARM ELF shared libraries, including:

- `libcoreclr.so`
- `libclrjit.so`
- `libSystem.Native.so`
- `libSystem.Globalization.Native.so`
- `libSystem.IO.Compression.Native.so`
- `libSystem.Security.Cryptography.Native.Android.so`
- diagnostic libraries `libmscordaccore.so` and `libmscordbi.so`

The inspected ELF files report ELF32, ARM/EABI5. Their dynamic dependencies include Android libraries such as `liblog.so`, plus `libc.so`, `libdl.so`, and `libm.so`. This is strong evidence that the pack is built for Android's native environment, but it is **not** evidence that the pack alone can launch a standalone CLI.

The package metadata calls it an internal implementation package not meant for direct consumption. The package contains no standalone `dotnet` executable, `hostfxr`, or `hostpolicy` in its file inventory. It is a runtime pack, not a complete installation.

## Important distinction: Linux ARM versus Bionic

NuGet publishes `Microsoft.NETCore.App.Runtime.linux-arm` and `Microsoft.NETCore.App.Host.linux-arm`, but these are Linux ARM assets and must not be assumed to run on Android/Bionic. The `linux-bionic` runtime line surfaced in upstream research is ARM64-focused; this investigation has not established an official `linux-bionic-arm` runtime/host package.

The Android ARM pack is therefore the best confirmed ARM32 CoreCLR starting point. The missing work is a compatible standalone host stack and validation of CoreCLR initialization outside an APK/Android app process.

## Reproduce the inspection

On Termux or Linux, install:

```sh
pkg install curl unzip coreutils binutils file
bash tools/inspect-android-arm-runtime-pack.sh
```

The script downloads the pinned NuGet package, calculates a local SHA-512 digest, extracts it, lists files, and reports ELF metadata. It does not install or execute the runtime.

Override the package version with:

```sh
DOTNET_RUNTIME_PACK_VERSION=11.0.0-rc.3.26522.148 bash tools/inspect-android-arm-runtime-pack.sh
```

## Next engineering steps

1. Inspect the matching Android ARM host package, if published, for apphost/host assets.
2. Inspect the .NET 11 Android SDK/runtime packaging targets to understand how the Android runtime pack is wired into app startup.
3. Determine whether `hostfxr` and `hostpolicy` can be built for Android ARM32/Bionic using the NDK and existing runtime pack.
4. Build a minimal native host that loads CoreCLR without requiring Java/JNI app startup.
5. Run a minimal managed console application on the actual ARM32 Termux device.
6. Only after that, create a Termux package recipe.

Do not use the official `linux-arm` host/runtime as a substitute: that target is not interchangeable with Android/Bionic. Do not add an installable package recipe until the real-device test passes.

## References

- [Android ARM runtime pack](https://www.nuget.org/packages/Microsoft.NETCore.App.Runtime.android-arm)
- [Linux ARM runtime pack](https://www.nuget.org/packages/Microsoft.NETCore.App.Runtime.linux-arm)
- [Linux ARM host pack](https://www.nuget.org/packages/Microsoft.NETCore.App.Host.linux-arm)
- [CoreCLR Android build guide](https://github.com/dotnet/runtime/blob/main/docs/workflow/building/coreclr/android.md)
- [Termux package recipe requirements](https://github.com/termux/termux-packages/wiki/Creating-new-package)
