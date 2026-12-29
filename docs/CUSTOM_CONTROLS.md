# 3D Braindance Edition Extended — custom controls

This fork extends upstream Braindance 0.6.2 for Cyberpunk 2077 **2.51**. Credit for the stereo renderer integration, SDK stand-in, hooks and upstream project goes to **vl3c**. Original project: https://github.com/vl3c/cyberpunk2077-3d-braindance-edition . Fork: https://github.com/sebastatu/cyberpunk2077-3d-braindance-edition-extended . The root MIT license and upstream history are preserved.

## Requirements and installation

- Cyberpunk 2077 2.51 on Windows; RED4ext 1.32 or newer.
- Mod Settings and a compatible REDscript compiler for the sliders and reset action. The menu was type-checked with REDscript 0.5.32. This does not establish compatibility with every REDscript release or mod collection.
- For native glasses-free 3D, the display's own working SDK/software must remain installed and registered. **Output = Auto** preserves native output when detected. This fork does not replace the real display SDK.
- Start from a working upstream 0.6.2 installation. Close the game, back up the existing Braindance plugin and settings script, then install the custom plugin and `FixedStereo.reds` from the generated add-on zip over them.
- Keep existing `.ini` settings. Enable **Fixed 3D** in **Mod Settings → 3D Braindance Edition**, then Apply. Neither updating these two files nor resetting adjustments changes the output format.

To restore upstream, close the game and replace the two custom files with their backed-up versions or reinstall upstream 0.6.2. Saved adjustment values are separate from the plugin; no save-game data is included in this repository.

## Keyboard controls

| Shortcut | Change per keypress/repeat |
| --- | --- |
| Alt+F3 | Convergence adjustment −5 percentage points |
| Alt+F4 | Convergence adjustment +5 percentage points |
| Alt+F5 | Depth adjustment −5 percentage points |
| Alt+F6 | Depth adjustment +5 percentage points |
| Alt+F7 | Reset IPD, screen size, depth, convergence and ADS depth for the session |
| Ctrl+F8 | Existing Fixed 3D toggle |

An adjustment shortcut enables Fixed 3D. Hotkeys are **session-only** and do not rewrite the sliders' saved values. Applying menu settings, another change to Mod Settings' `user.ini`, or restarting reloads saved slider values. Use the sliders and Apply for persistent settings.

The plugin subclasses only the foreground window owned by the game process. It consumes Alt+F3 through Alt+F7, including Alt+F4 before Windows can turn it into a close command. The window's close button and unrelated messages still follow the original window procedure. Other apps are untouched.

## Sliders and reset

- **Depth adjustment (%)**: −100 to +200, default 0. Scales eye separation by `1 + adjustment / 100`, on top of the game's Depth setting and your IPD. −100 is flat; +100 doubles separation.
- **Convergence adjustment (%)**: −90 to +300, default 0. Scales the distance derived from Screen size by `1 + adjustment / 100`. Negative is nearer and positive farther. This is a relative distance control, not NVIDIA 3D Vision's driver implementation.
- **Aiming depth (%)**: 0 to 50, default 20. Retains a modest fraction of normal separation when ADS would otherwise go flat. It blends through the game's existing aim transition. 0 restores upstream behavior. The adjustment is used only when the game aim flag and settings fields pass the original code checks.
- **Reset 3D adjustments to defaults**: restores IPD 65 mm, Screen size 50, depth 0, convergence 0 and aiming depth 20. The switch clears itself; Apply saves the new values. Output and the Fixed 3D switch are preserved. Mod Settings' normal Restore Defaults action remains available too.

Weapon rendering retains upstream's ray-tracing restrictions. This fork adds stereo depth; it does not change weapon accuracy, damage, or aim assistance. How a particular gun's sights and close objects look still needs display-specific in-game testing.

## Building

The upstream MinGW-w64 build continues to work:

```sh
./build.sh
tests/run-native-tests.sh --skip-build
./build.sh dist
```

On Windows, Git Bash/MSYS2 needs 64-bit MinGW GCC and windres on PATH. On Linux, use the cross-compiler described in `tests/README.md` and Wine for native tests. Full release zips include the complete upstream installation layout.

For a portable Windows LLVM-MinGW compiler, use the repository-local Python helper:

```powershell
python tools/build-controls.py --compiler-bin "C:/path/to/llvm-mingw/bin" --test --package
```

It builds the plugin and SDK stand-in, runs the camera-hook test suite when `--test` is set, and creates `dist/Braindance-Extended-0.6.2-controls.1.zip` with the plugin, menu script, instructions, the original MIT license and compiler-runtime license notices when `--package` is set. That zip is an **add-on for an existing upstream 0.6.2 installation**, not a complete first-time installer. The helper does not download tools or install anything into the game.

## Validation and limits

The detected installation used for preparation has Cyberpunk 2077 **2.51**, RED4ext **1.32.3**, Mod Settings **0.2.39**, Codeware **1.23.1**, ArchiveXL **1.29.5**, TweakXL **1.13.2**, and Cyber Engine Tweaks **1.40.0**. The menu type-check used REDscript **0.5.32**. These are detected/compilation-validation versions, not a claim that the new custom controls have already been visually tested in game.

- 191 native camera/frame-generation/weapon/HUD tests passed locally with LLVM-MinGW 20261215 (x86_64 UCRT), including six new tests for control bounds, reset values, ADS transitions, native-output preservation, saved values and Alt+F4 consumption.
- The menu script was incrementally type-checked with REDscript 0.5.32 against cached installed game/framework types. This checks script compilation, not the interactive reset workflow.
- The code still needs visual validation on the user's physical SR display. Passing unit tests does not establish comfort or perfect sight alignment for every weapon, FOV or ray-tracing mode.
- `tests/native/tinytest.h` has a small conditional adjustment for LLVM's builtin jump-buffer type. The GCC path is unchanged.

The custom source is based on tag `v0.6.2` (`4513c487cb1d8358dcd76eeffcb240ddf862add8`); this fork also retains later upstream documentation commits. The DLL keeps the upstream numeric compatibility version 0.6.2 and records `0.6.2-controls.1` in its setup log.

## Prepared release status

A future custom release can use the distinct tag **`v0.6.2-extended.1`**, separate from upstream's `v0.6.2`. The source commit and package checksum must be recorded with that release. The local compiled add-on has been prepared and audited; no GitHub Release or release tag has been published as part of creating this fork.

The add-on DLL and menu script were compared byte for byte with the working installed custom build. Packaging does not modify the installation. The source repository excludes user settings, logs, credentials and proprietary game files. The add-on ZIP excludes vendor SDK binaries; it requires the real display SDK already installed separately. See [third-party notices](../THIRD_PARTY_NOTICES.md) for the build runtime notices retained with the package.
