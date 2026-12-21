# ARM32 optimization — not yet applicable

> **There is no working dotnet-termux runtime build yet.** The previous version of this document described optimizations, memory use, performance, and binary sizes as if this repository already shipped a tested ARM32 runtime. Those measurements and build settings were not produced by this project and are withdrawn.

## Target ABI

The target device reports:

- Kernel architecture: `armv8l`
- Termux package architecture: `arm`
- Android ABI: `armeabi-v7a`
- C library: Android Bionic

The target is a 32-bit ARM userspace even though the CPU/kernel may support ARM64.

## No tuning values are prescribed yet

Do not apply the previous suggested C/C++ flags, GC limits, ReadyToRun RID, or performance estimates as project defaults. They were not validated against a working Android ARM32 CoreCLR build.

In particular:

- Do not assume every ARMv7 device supports NEON.
- Do not force `-mcpu=cortex-a9` or hard-float flags without matching the actual Android ABI/toolchain configuration.
- Do not use the fictional `linux-arm32-termux` RID.
- Do not publish performance or memory figures without measurements from a real device.

## Required measurements after bring-up

Once a runtime executes on the target device, record:

1. Exact .NET runtime and SDK versions.
2. ELF architecture, ABI attributes, and dynamic dependencies.
3. Startup time for a minimal console app.
4. Managed allocation and GC behavior.
5. Peak resident memory on the target device.
6. JIT throughput and steady-state benchmark results.
7. Threading, file I/O, networking, globalization, and cryptography tests.

All results must include the device model, Android API level, Termux version, build configuration, and test command.

See [the ARM32 runtime-pack investigation](ANDROID_ARM32_RUNTIME_PACK.md) for the current engineering status.
