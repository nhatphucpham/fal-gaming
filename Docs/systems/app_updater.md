# App updater

## Purpose

Tells the person that a newer Windows version is out and puts it in place of
the app. It makes no releases (see [Build and test](../build.md#windows-release)).

## Layer and files

- Layer: system. Code: `Systems/App/app_updater.gd` (`AppUpdater`), a child of
  `StudioScreen`. `Scenes/Studio/update_sheet.gd` (`UpdateSheet`) is its page.
- `Tools/Installer/falemag.iss` opens the app again when given `/relaunch=1`.

## Data

`update.json` of the latest release, which `release.yml` writes in the shape of
GitHub's API answer; asked without a key and telling nothing about the person.
It is not the API itself, which answers an address only 60 times an hour, shared
with every other program and person behind it. Used: `tag_name`, the asset `Falemag-Setup-<version>.exe` with its
`size` and `digest`, and the lines of `body` under "## Có gì mới".

## Behaviour

- Works only in a Windows build with `config/version`, which `release.yml`
  stamps. Elsewhere `is_supported` is false and nothing is asked.
- Looks 5 s after the start, then every 6 hours, and when asked. Being offline
  shows nothing, except on the page.
- The download starts only when the person says so. It goes to `user://updates`,
  is polled (never blocks a frame), fails after 30 s without a byte, and goes on
  when the page is left.
- The installer must come from this repository's releases and match the
  release's SHA-256; anything else is deleted. That guards against a broken
  file, not against somebody who can publish releases.
- Once ready it is installed at once if the page is open; else the page offers
  it. `install()` starts the installer with `/SILENT /NORESTART /relaunch=1` and
  quits. Scripts are saved at every change, so nothing is lost.
- `user://updates` is emptied before each check by itself.

## Public API

| Member | Kind | Description |
| --- | --- | --- |
| `state` | property | `IDLE`, `CHECKING`, `LATEST`, `CHECK_FAILED`, `FOUND`, `DOWNLOADING`, `DOWNLOAD_FAILED`, `READY` |
| `version`, `size_bytes`, `news` | properties | The newer version; `version` is "" when none is known |
| `failed_check_code` | property | HTTP code of the last failed check, 0 without a whole answer; the page says which it was |
| `has_update()`, `check()`, `download()`, `cancel_download()` | methods | See above |
| `install() -> bool` | method | Quits the app; false when the installer did not start |
| `changed()`, `progressed(share)` | signals | Another state; 0 to 1 while downloading |

## Log events

| Level | Event | Fields |
| --- | --- | --- |
| info | `update_started` | `from`, `to` |
| warn | `update_check_failed` | `reason` |
| warn | `update_failed` | `version`, `reason` |

## How to extend

Another platform needs its own asset name and `install()`.

## Tests

`Tests/app_updater_test.gd` runs it against a small server of its own.
`Tools/Installer/test_installer.ps1` updates an open app on Windows.

## Known limits

- Versions up to 0.3.1 do not have it and are updated by hand once.
- Versions 0.4.0 to 0.4.3 ask the API and fail with "Xem lại mạng" while its
  60 answers are used up; trying again within the hour helps.
- A release without `update.json` cannot be found by the app.
- The system's proxy settings are not used.
