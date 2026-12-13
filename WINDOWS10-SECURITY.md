# Windows 10 security baseline

Offline single-player only. No gameplay, AI or graphics changes in this phase.

## Build
Use Visual Studio 2022 C++ desktop workload, Windows SDK, CMake and Git. Obtain SDL2, SDL2_mixer, SDL2_ttf, GLEW, zlib and FFmpeg from official maintainers; record exact versions, source URLs, SHA-256 hashes, licenses and transitive DLLs. Verify against trusted upstream metadata where available. Stage packages in the existing CMake third-party layout only after review. No versions are approved yet.

After staging dependencies, run in an isolated checkout:

```powershell
cmake -S . -B build64 -G 'Visual Studio 17 2022' -A x64 -DMC2_WINDOWS_HARDENING=ON
cmake --build build64 --config Release --target mc2
```
The existing post-build step copies into full_game. Do not use a live retail installation as the checkout. Build resource targets and stage verified DLLs before runtime tests.

## Acceptance gates
- Review build scripts and dependency CMake files before execution.
- Check exact dependency versions against published security advisories.
- Scan staged files and compiled binaries with updated antivirus; inspect PE imports and mitigations with dumpbin.
- Test in an isolated, patched Windows 10 22H2 x64 VM with networking disabled: startup, video, audio, campaign, save/load, mission completion and shutdown.
- Record hashes, build logs and test results.

## Status
Initial executable hardening added. Static libraries are not explicitly hardened by this change. Build, dependency verification, full source audit and runtime tests remain pending. No binaries have been approved. Antivirus scans cannot guarantee absence of malware.
