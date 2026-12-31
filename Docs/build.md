# Build and test

Part of the code is C++ in a GDExtension, so the native library must be built
before Godot opens or imports the project. Without it Godot logs that
`res://falemag.gdextension` cannot be loaded and that the `ShapeCanvas` class is
missing, and no figure is drawn.

## Requirements

- Godot 4.7.2 standard edition and its export templates.
- Python 3 and SCons (`python -m pip install scons`): 4.11 or later on
  Windows, since older versions do not find Visual Studio 2026; 4.0 or later
  elsewhere.
- A C++17 compiler: Visual Studio 2022 or 2026 Build Tools (MSVC) on Windows, GCC or
  Clang on Linux. Android builds also need the Android NDK `28.1.13356709`
  installed through the Android SDK, with `ANDROID_HOME` set. Web builds need
  Emscripten 4.0.20 activated through emsdk.
- The `Native/godot-cpp` submodule (`git submodule update --init`).

## Build the extension

Run SCons from the repository root. If `scons` is not on your PATH (common
with the Microsoft Store Python), use `python -m SCons` instead. The first
build also compiles godot-cpp and takes a few minutes; later builds only
recompile changed files.

| Target | Command |
| --- | --- |
| Editor and debug builds on this machine | `scons target=template_debug` |
| Release export on this machine | `scons target=template_release` |
| Android arm64 | `scons platform=android arch=arm64 target=template_debug` (debug APK) or `target=template_release` |
| Android arm32 (older phones) | `scons platform=android arch=arm32 target=template_debug` or `target=template_release` |
| Web (no threads) | `scons platform=web threads=no target=template_debug` or `target=template_release` |

Libraries are written to `bin/` with names such as
`libfalemag.windows.template_debug.x86_64.dll`, matching the entries in
`falemag.gdextension`. The `bin/` folder is ignored by Git. Build the matching
library for each platform and export type (debug or release) before
exporting.

godot-cpp is pinned to `10.0.0-stable` and built against the Godot 4.7 API
(`api_version` in `SConstruct`). The extension needs Godot 4.7 or later.

## Validate

For a first-time setup on Windows (Git, Python, Visual Studio Build Tools
and Godot, with PowerShell commands) see the README, section "Set up, build
and test on Windows".

On Windows, `Tools/build_and_test.bat` does the build, the import and every
test in `Tests/`, and stops with a hint at the first setup step that fails
(Godot missing or not 4.7, assets left as Git LFS pointers, no Python 3,
`Native/godot-cpp` empty, a failed build or import). It updates the submodule
and installs or upgrades SCons to 4.11 or later itself, and warns when SCons
fell back to MinGW instead of MSVC. The smoke test runs first and stops the
run if it fails; the other tests then all run in name order and the failed
ones are listed at the end. Last, like CI, it starts the main scene
headless for 60 frames (`--quit-after 60`), enough to load the studio. It finds the Godot
console executable through the `GODOT` variable or its `DEFAULT_GODOT` line,
runs from the repository root wherever it is started, and waits for a key at
the end so a double-clicked window stays open (`nopause` skips that, `editor`
opens the editor after the tests pass). It runs every `Tests/*_test.gd`, so a
new test file is picked up without editing it; keep helper scripts in
`Tests/` named otherwise, such as `*_kit.gd`.

When `GODOT` is not set, the `.bat` looks for a Godot 4.7 console
executable at `DEFAULT_GODOT` (`C:\Godot\...`), then on `PATH`, then under
`C:\Godot`, `Program Files\Godot`, Downloads and Desktop, subfolders
included. The `.sh` takes `godot` from `PATH` when it reports 4.7, and
otherwise searches those folders up to four levels deep.

Both scripts stop early when `Assets/Sfx/arrow.wav` is missing (a clone or
checkout that did not finish) or is still a Git LFS pointer.

`Tools/build_and_test.sh` does the same steps in bash: Git Bash or MSYS2 on
Windows (it passes Windows paths to Godot and turns off MSYS path rewriting,
and prefers the python.org `py` launcher so SCons uses MSVC rather than
MSYS2's MinGW), and Linux, where it builds the `.so` and looks for
`Godot_v4.7*_linux.x86_64` in `~/Godot`, `~/Downloads`, `~/Desktop` and
`/opt/godot`. On Linux it accepts SCons 4.0 or later, and when pip cannot
install it (a system Python that blocks pip) it suggests the package manager
or a virtual environment.

After building, run the editor import and every `Tests/*_test.gd` as shown in
the README; `Tests/mcp_server_test.py` runs with Python. What each test covers
is in the page of its system. Tests that touch the settings file point
`AppSettings.path` at `user://settings_test.json`, and those that write scripts
have a folder of their own, so the user's are left alone.

The first import of a fresh checkout loads the extension mid-scan, and Godot
4.7.2 then crashes on exit (exit code 134). Running the import again
succeeds. CI avoids it by writing
`res://falemag.gdextension` to `.godot/extension_list.cfg` before importing.

A full CI run (see [CI](#ci)) builds debug and release libraries for Linux x86_64, Windows x86_64,
and Android arm64 and arm32, and uploads
them as workflow artifacts. It then runs the import and the
tests with the Linux library, and checks that the Android
export contains its own.
After the tests it runs the performance probe twice, headless and under a
virtual display (`xvfb-run`, Mesa's software OpenGL), each time with
`--budget=Docs/perf_budget.json`, and writes the per-scene table to the job
summary; a scene over its budget fails the job.
A Windows job writes a film with Windows' own encoders and films the sample
screenplay (see [Film export](systems/film_export.md)).
These checks do not replace testing an exported build on the target device.

## Performance probe

`Tools/perf_probe.gd` opens the studio and plays its sample, and prints per scene the CPU time per frame, redraws,
draw calls, frames drawn, nodes and memory. It is a separate command, not
part of `Tools/build_and_test.sh` or `.bat`; run it before and after a change
and put both numbers in the pull request:

```bash
godot --headless --path . --script res://Tools/perf_probe.gd -- --budget=Docs/perf_budget.json
xvfb-run -a -s "-screen 0 400x700x24" godot --rendering-driver opengl3 --audio-driver Dummy --resolution 360x640 --path . --script res://Tools/perf_probe.gd -- --budget=Docs/perf_budget.json
```

What each number means, the budget and its rules are in
[Performance](systems/performance.md).

## CI

`Tools/`, `Tests/` and `Scenes/Dev/` are left out of every export preset.

A pull request gets a short run: the Linux library, the import, the tests and
the performance probe. `side_combination_test.gd`, by far the slowest test,
tries only one body there (`BODIES` in the `godot` job). The full run adds the other
bodies, the Windows and Android libraries, the film on Windows and the
Android export. It runs on `master`, on a pull request that touches C++, the export
presets or the film export (`FULL_PATHS` in the `scope` job), and by hand on
any branch: **Actions > CI > Run workflow**. So a mistake in another body can
show up only after the merge: look at the run on `master`, or run
`Tests/side_combination_test.gd` with `-- --body=` for the bodies a change
touches.

CI runs once per commit: on pull requests, and on pushes to `master`. A
branch without a pull request is not built. A newer commit on a pull request
cancels the run for the older one. Builds on `master` are never cancelled.
Their `pages` deploys go one at a time: a running one finishes, and of those
waiting only the last to arrive is kept. A deploy whose commit is older than
one already published is skipped, so a slow run cannot put an old build back
on the site; to go back to an older version, revert the commit. A pull request with merge conflicts is not built
until they are resolved.

The Linux jobs run on the pinned `ubuntu-24.04` image, not `ubuntu-latest`,
so a runner image update cannot change the compiler, glibc or Android SDK
under the build without a commit. To move to a newer image, replace
`ubuntu-24.04` everywhere in `.github/workflows/` (the `runs-on` keys and
the `os:` entries of the native matrix) in its own pull request, and check
that every job still passes.

On pull requests a separate `Docs` workflow checks that code changes also
update the documentation; see [Coding conventions](conventions.md), section 8.

## Sound files

`Tools/make_sfx.gd` writes every sound under `Assets/Sfx/` from code (a
seeded synthesizer, so the same script gives the same bytes). Run it after
changing a sound, then import so Godot picks up the files:

```
godot --headless --path . --script res://Tools/make_sfx.gd
godot --headless --editor --path . --import
```

It prints each file's size and peak. The files are WAV because Godot cannot write
OGG Vorbis; see [Audio](systems/audio.md).

## Films

`python3 Tools/render_screenplay.py <script.txt> <film.mp4>` films a
screenplay; `--short-side 540` makes a quick draft. Requirements and limits
are in [Stage](systems/stage.md).

## Adding C++ classes

Put shared engine glue in `Native/src/` and each system in its own folder,
`Native/src/<system>/` (SConstruct compiles `Native/src/*.cpp` and
`Native/src/*/*.cpp`). Register each class in
`Native/src/register_types.cpp`, and rebuild. Use
`GDREGISTER_RUNTIME_CLASS` for nodes that should not run inside the editor.
`Native/` holds a `.gdignore` so Godot does not import it.

## Windows release

The `Release` workflow (`.github/workflows/release.yml`) builds
`Falemag-Setup-<version>.exe` with Inno Setup from `Tools/Installer/falemag.iss`.
To publish: **Actions > Release > Run workflow** on `master`, with a version
such as `0.1.0`. It refuses a version that exists and a commit whose CI has
not passed, then creates the tag `v<version>` and the GitHub release with the
installer and its SHA-256.

- The version is stamped into `project.godot` (`config/version`) during the
  build only; nothing is committed.
- It installs for the current user under `%LOCALAPPDATA%\Programs\Falemag`,
  without administrator rights. A newer version installs over the old one.
  Scripts, settings and the props and sounds the user took in live in
  `%APPDATA%\Godot\app_userdata\Falemag`, exported films in the Videos folder; both
  survive an upgrade and an uninstall, which `test_installer.ps1` checks.
- `news` is optional: what is new, in Vietnamese, its points separated with `;`.
  It becomes the release's "Có gì mới", the only part the app shows on its
  update page. Every installed app offers the release within hours; it needs
  the asset name `Falemag-Setup-<version>.exe` and `update.json`, which the
  workflow adds, so do not publish a release by hand. See
  [App updater](systems/app_updater.md).
- The installer is not signed, so Windows SmartScreen warns on first start.
- `Tools/Installer/test_installer.ps1` installs, starts, upgrades (closed,
  and open as the app's own update does) and uninstalls it on the Windows runner. Pull requests that touch the packaging
  run the same build and test without publishing.
- `Tools/Installer/falemag.ico` is the app icon at 16 to 256 pixels; remake it
  when the icon changes.

## Android

The `Android` preset builds an APK for arm64 phones (Android 7.0 and later)
without a custom Gradle build. Choices made to keep it light:

- Only `arm64-v8a` is exported. Dropping 32-bit ARM and x86 roughly halves
  the APK; every phone sold since about 2017 is arm64. Enable
  `architectures/armeabi-v7a` only if a target device needs it.
- The renderer is GL Compatibility (OpenGL ES 3.0), which runs on low-end
  GPUs. Textures import with ETC2/ASTC compression
  (`rendering/textures/vram_compression/import_etc2_astc`), which Android
  export requires and which keeps GPU memory low.
- The screen is held in portrait (`display/window/handheld/orientation`),
  uses immersive mode, and stretches with `aspect="expand"` so tall phone
  screens get more spacing instead of black bars.
- The `INTERNET` permission is on for the TTS service.

Before the GDExtension was added, a debug export was about 28 MB and a
release export about 26 MB; almost all of it is the engine library, and the
native library adds little. A custom engine build
with unused modules disabled can shrink it further when that matters.

### Export locally

1. Install the Android SDK (platform-tools, build-tools) and JDK 17, then set
   their paths in **Editor > Editor Settings > Export > Android**. The
   `ANDROID_HOME` and `JAVA_HOME` environment variables work too.
2. Install the 4.7.2 export templates.
3. Export from the editor (**Project > Export > Android**), or from a shell:

```sh
"$GODOT" --headless --path . --export-debug "Android" build/android/Falemag.apk
```

Godot signs debug builds with the debug keystore from Editor Settings, or the
one named by `GODOT_ANDROID_KEYSTORE_DEBUG_PATH`, `_USER` and `_PASSWORD`. A
release build needs your own keystore through the matching
`GODOT_ANDROID_KEYSTORE_RELEASE_*` variables; never commit a keystore.

A full CI run exports a debug APK and uploads it as the
`falemag-android-debug` artifact, kept for seven days. It proves the preset
exports; it does not run the app. Install the APK on a real low-end phone
(`adb install -r Falemag.apk`) to check performance.

### Native libraries

`falemag.gdextension` lists `android.debug.arm64` and `android.release.arm64`
(plus arm32, which the preset does not export yet). Build the matching `.so`
with the Android NDK before exporting; the preset packages it into the APK
without a Gradle build. In CI the `android` job downloads the
`falemag-android-arm64` library from the `native` job.

## Web

The `Web` preset runs the studio in a browser. Choices:

- **No threads** (`variant/thread_support=false`). The page runs without the
  `Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy` headers, so it
  works on GitHub Pages and in Safari on iOS. Audio is slightly more prone to
  crackle under load than a threaded build.
- **GDExtension support** (`variant/extensions_support=true`). Needed for the
  C++ code. The engine is about 10.6 MB gzipped instead of 10.1 MB. The C++
  library must be built with `platform=web threads=no` to match, before exporting.
- ETC2/ASTC and S3TC/BPTC textures are both exported, so phones and desktops
  each get a compressed format.
- It is a progressive web app: on iPhone, **Share > Add to Home Screen**
  opens it full screen in portrait (`progressive_web_app/orientation`).

CI neither builds nor publishes it: the site has the guide instead (see
[Guide site](#guide-site)), so check this preset by hand before relying on it.

To try a build locally, export it and serve the folder over HTTP (opening
`index.html` from disk does not work):

```sh
"$GODOT" --headless --path . --export-release "Web" build/web/index.html
python3 -m http.server --directory build/web 8000
```

## Guide site

<https://nhatphucpham.github.io/fal-gaming/> shows the guide to JSON
screenplays and the agent kit's files (see
[Screenplays for agents](systems/screenplay_agents.md#the-web-page)). Every CI
run makes it in the `godot` job and uploads it as `falemag-guide-site`; on
pushes to `master` the `pages` job publishes it. This needs
**Settings > Pages > Source: GitHub Actions** turned on once in the
repository. To make it here, in a new or empty folder:

```sh
python3 -m pip install markdown==3.11.5
python3 Tools/make_guide_site.py --godot "$GODOT" build/site local
python3 -m http.server --directory build/site 8000
```
