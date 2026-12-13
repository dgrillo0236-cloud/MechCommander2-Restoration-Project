# Experimental Windows 10 x64 test plan

Not a release or a standalone game. Use only legally obtained retail game data.
Do not distribute retail assets. Review original source and third-party licenses before sharing binaries.
Use an isolated, snapshotted Windows 10 22H2 x64 VM with current available security updates and a supported graphics driver/OpenGL implementation. Windows 10 ordinary support has ended; use ESU where applicable. Keep networking disabled during game tests.

## Before launch
- Confirm successful managed build, inspect PE-security.txt, Defender-status.json, source-commit.txt and vcpkg-status.txt.
- Verify SHA256SUMS.txt against every packaged file other than the manifest itself.
- Scan again using updated antivirus in the VM. A clean scan is not proof of safety.
- Install official Microsoft Visual C++ 2015-2022 x64 redistributable if needed.
- Copy a legally installed game into a disposable test directory; preserve original executable and data. Follow upstream restoration instructions for required data layout and license anchor. Do not overwrite Mc2Rel.exe.
- Place mc2.exe and packaged runtime DLLs in the disposable game directory only after reviewing file conflicts. Do not run as administrator.

## Test cases
Record pass/fail, OS build, GPU/driver, resolution, source commit, screenshots and crash logs.
1. Launch and exit; check missing DLL errors.
2. Main menu, options, resolution and input.
3. Intro cinematics and audio playback.
4. Start tutorial and first campaign mission.
5. Camera, selection, movement, combat, mission completion.
6. Save, exit, reload and resume.
7. Repeat launch and play for 30 minutes; observe memory and crashes.
8. Verify offline operation; do not test multiplayer.

## Release gates
Resolve missing runtime dependencies, review dependency vulnerabilities and licenses, verify actual Windows 10 runtime behavior, and review source security warnings before public distribution. No graphics or AI changes until baseline is recorded.

## Startup diagnostics
Launch from the prepared game directory (system.cfg must be present and nonempty). If startup fails, preserve mc2_stdout.log before relaunching; it is overwritten each run. A Windows unhandled exception after main starts may produce mc2-crash-*.dmp in the working directory. Keep the exact mc2.exe and mc2.pdb from this package together for symbolication. Dumps can contain private process memory; do not post them publicly. No dumps are uploaded automatically. Early loader failures, fail-fast exceptions and unwritable directories may prevent dump creation. The preflight checks only system.cfg, not every game asset.
