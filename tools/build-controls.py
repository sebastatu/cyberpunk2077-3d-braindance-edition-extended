#!/usr/bin/env python3
"""Build the custom Windows plugin with an existing LLVM-MinGW toolchain."""
from pathlib import Path
import argparse
import hashlib
import shutil
import subprocess
import zipfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compiler-bin', type=Path, required=True,
                        help='Existing LLVM-MinGW bin directory; nothing is downloaded')
    parser.add_argument('--test', action='store_true', help='Run native camera-hook tests')
    parser.add_argument('--package', action='store_true', help='Create an add-on zip for upstream 0.6.2')
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    compiler = args.compiler_bin.resolve() / 'x86_64-w64-mingw32-gcc.exe'
    resources = args.compiler_bin.resolve() / 'x86_64-w64-mingw32-windres.exe'
    for tool in (compiler, resources):
        if not tool.is_file():
            parser.error(f'Missing tool: {tool}')
    (root / 'build/tests').mkdir(parents=True, exist_ok=True)

    def run(command):
        subprocess.run([str(x) for x in command], cwd=root, check=True)

    common = ['-O2', '-Wall', '-Wextra', '-Wno-unused-parameter', '-Werror', '-std=gnu11',
              '-shared', '-static', '-Wl,--no-insert-timestamp', '-Wl,--dynamicbase',
              '-Wl,--nxcompat', '-Wl,--high-entropy-va']
    run([resources, '-I', 'src', 'src/version.rc', '-O', 'coff', '-o', 'build/version.o'])
    run([resources, '-I', 'src', '-DBD3D_AUTOSETUP', 'src/version.rc', '-O', 'coff',
         '-o', 'build/version-autosetup.o'])
    run([compiler, *common, '-o', 'build/Odyssey3DSDK.dll', 'src/braindance3d_sdk.c',
         'build/version.o', '-luser32'])
    run([compiler, *common, '-o', 'build/Braindance3D.dll', 'src/braindance3d_autosetup.c',
         'src/braindance3d_menus.c', 'src/braindance3d_framegen.c',
         'build/version-autosetup.o', '-ladvapi32', '-lversion', '-ldxguid', '-luuid'])
    for source, relative in [
        ('build/Odyssey3DSDK.dll', 'bin/x64/Braindance3D/GameLauncherData/core/Odyssey3DSDK.dll'),
        ('build/Braindance3D.dll', 'red4ext/plugins/Braindance3D/Braindance3D.dll'),
    ]:
        destination = root / 'package' / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(root / source, destination)
    if args.test:
        run([compiler, '-O1', '-g', '-std=gnu11', '-Wall', '-Wextra', '-Wno-unused-parameter',
             '-Wno-unused-function', '-Wno-unused-but-set-variable', '-Wno-missing-field-initializers',
             '-Werror', '-static', '-Itests/native', '-Isrc', '-o', 'build/tests/test_framegen.exe',
             'tests/native/test_framegen.c', '-luser32', '-ladvapi32', '-lversion', '-lole32'])
        run([root / 'build/tests/test_framegen.exe'])
    if args.package:
        archive = root / 'dist/Braindance-Extended-0.6.2-controls.1.zip'
        archive.parent.mkdir(parents=True, exist_ok=True)
        entries = {
            'red4ext/plugins/Braindance3D/Braindance3D.dll': root / 'build/Braindance3D.dll',
            'r6/scripts/Braindance3D/FixedStereo.reds': root / 'package/r6/scripts/Braindance3D/FixedStereo.reds',
            'Braindance-custom-controls.md': root / 'docs/CUSTOM_CONTROLS.md',
            'LICENSE': root / 'LICENSE',
            'THIRD_PARTY_NOTICES.md': root / 'THIRD_PARTY_NOTICES.md',
        }
        for notice in (root / 'licenses').glob('*.txt'):
            entries['licenses/' + notice.name] = notice
        with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as z:
            for name, source in entries.items():
                z.write(source, name)
        checksum = hashlib.sha256(archive.read_bytes()).hexdigest()
        archive.with_suffix('.zip.sha256').write_text(f'{checksum}  {archive.name}\n', encoding='ascii')
        print(f'Created add-on package: {archive}')
    print('Build complete. No game files were installed or changed.')


if __name__ == '__main__':
    main()
