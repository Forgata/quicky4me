# quicky4me

quicky4me is a small Windows desktop application built with Rust and `eframe`. Its release launcher downloads the latest Windows executable from this repository and can register scheduled tasks to check for updates.

## Installation

1. Download or clone this repository and open `src\init`.
2. Run `init.bat`. It copies the launcher files to `%LOCALAPPDATA%\quicky4me`, registers a recurring task and a logon task, then starts the launcher.
3. The launcher downloads the latest `quicky4me.exe` release asset, installs it as `app\quicky.exe`, and starts the application.

The scheduled tasks run the launcher hidden. The recurring task checks every 30 minutes; the logon task checks when the user signs in. Windows policy or permissions may prevent task registration. If registration fails, run the installer with appropriate permissions or ask the device administrator.

The launcher needs internet access to check GitHub Releases and retrieve the executable. It stores its version marker and application files under `%LOCALAPPDATA%\quicky4me`.

## Building

Install the stable Rust toolchain and build on Windows:

```powershell
cargo build --release
```

The executable is written to `target\release\quicky4me.exe`. The application image is embedded at compile time from `src\image1.jpg`.

Useful local checks:

```powershell
cargo fmt --check
cargo check
cargo test
```

## Updating and uninstalling

The launcher checks the latest GitHub release when it runs. It compares the release tag with its local version marker and downloads the executable if the version changed or the installed executable is missing.

To uninstall, remove the scheduled tasks and installation folder for the current Windows user:

```powershell
schtasks /Delete /TN "runnerquicky4me" /F
schtasks /Delete /TN "runnerquicky4me_Logon" /F
Remove-Item "$env:LOCALAPPDATA\quicky4me" -Recurse -Force
```

You can also remove the `quicky4me` shortcut from the Start Menu.

## Releases

Release automation is configured in `release.toml`. It builds the Windows executable and uses GitHub CLI (`gh`) to create a GitHub Release. Release maintainers need the Rust toolchain and an authenticated GitHub CLI installation.

## Security

See [SECURITY.md](SECURITY.md) for reporting instructions and notes about the updater.

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE).
