#!/data/data/com.termux/files/usr/bin/bash
# Retired: this legacy script does not produce a working Android ARM32 .NET runtime.
# See PATCHING_GUIDE.md for the current status and porting requirements.
printf '%s\n' 'ERROR: This legacy installer/patcher is disabled.' >&2
printf '%s\n' 'Changing a glibc ELF interpreter does not make CoreCLR compatible with Bionic.' >&2
printf '%s\n' 'No native Android ARM32 runtime is available from this repository yet.' >&2
printf '%s\n' 'Read: https://github.com/rianalwis0v0-a11y/dotnet-termux/blob/work/dotnet11-arm32-bionic/PATCHING_GUIDE.md' >&2
exit 1
