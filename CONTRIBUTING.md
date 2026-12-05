# Contributing

## Development setup

Install the stable Rust toolchain and use Windows for testing the launcher and scheduled-task installer. Clone the repository, then run:

```powershell
cargo check
cargo fmt --check
cargo test
```

Build a release executable with:

```powershell
cargo build --release
```

## Changes

- Keep changes focused and explain user-visible behavior changes.
- Test Rust changes with the checks above.
- Test changes to `src\init\init.bat` and `src\init\launcher.ps1` on Windows.
- Do not commit credentials, signing keys, or other secrets.

## Release changes

Release automation is configured in `release.toml` and requires an authenticated GitHub CLI (`gh`) because its hook creates a GitHub Release. Coordinate version bumps and releases with the repository maintainers.
