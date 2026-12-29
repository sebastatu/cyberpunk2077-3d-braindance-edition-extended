# Third-party notices

## Original Braindance project

Original author: **vl3c**. Original project: https://github.com/vl3c/cyberpunk2077-3d-braindance-edition .

The original MIT license and copyright notice are preserved in [LICENSE](LICENSE) and included in the compiled add-on ZIP. This fork's controls and documentation are distinct custom changes; no upstream endorsement is implied.

## Windows build runtimes

The prepared Windows DLL was built with the official LLVM-MinGW 20261215 x86_64 UCRT toolchain: https://github.com/mstorsjo/llvm-mingw . Native compilation can include runtime support from LLVM/compiler-rt and MinGW-w64. The package retains their license notices:

- [LLVM license with Apache 2.0 / LLVM exceptions and legacy notices](licenses/LLVM-LICENSE.txt), copied from the exact downloaded toolchain's `LICENSE.TXT`.
- [MinGW-w64 project license](licenses/MINGW-W64-COPYING.txt), from the official MinGW-w64 project.
- [MinGW-w64 runtime notices](licenses/MINGW-W64-RUNTIME.txt), from the official runtime notice collection.

MinGW-w64 source and notices: https://github.com/mingw-w64/mingw-w64 . The toolchain executables are not distributed in the add-on package. Windows/UCRT system DLLs are dynamically provided by the operating system and are not included.

## Separately installed components

Cyberpunk 2077, RED4ext, Mod Settings, REDscript, the display vendor's SDK/software and other game frameworks remain separate installations. Their code and binaries are not bundled in this add-on ZIP. The compiled zip contains only this fork's plugin, its menu script, usage documentation and license notices. No proprietary game or vendor SDK files, private configuration, logs or credentials are distributed.
