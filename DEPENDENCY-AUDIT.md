# Dependency audit — run 49158736405

Archive size and SHA-256 matched the LFS pointer. Inventory contained 157 entries, including directories. No unsafe paths detected by the existing check. This does not establish provenance or malware safety.

SDL2, SDL2_mixer, SDL2_ttf, GLEW and zlib headers and libraries are present. FFmpeg headers and libraries are absent. Four GLEW diagnostic EXEs are present and should not be distributed with the game. Exact binary versions and origin remain unverified.

## Migration plan
Use a reviewed, pinned Microsoft vcpkg registry baseline and manifest for sdl2, sdl2-mixer, sdl2-ttf, glew, zlib and ffmpeg. Inspect port recipes and transitive dependencies, select required audio/video codec features, review advisories and licensing, then adapt all CMake targets and remove hardcoded bundled-library fallback paths in the managed build. Verify runtime DLL deployment. Keep archive-based build blocked. No package baseline has yet been selected or approved.

Run: https://github.com/dgrillo0236-cloud/MechCommander2-Restoration-Project/actions/runs/49158736405
