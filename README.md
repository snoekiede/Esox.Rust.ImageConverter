# EsoxConvert

A small Rust CLI tool to convert images between formats.

## Features

- Simple command-line interface using `clap`
- Reads input format from file content (not just extension)
- Writes output format based on output extension
- Explicit JPEG alias support for output: `.jf`, `.jif`, `.jfi`, `.jpe`, `.jpg`, `.jpeg`

## Requirements

- Rust toolchain (Cargo)

## Build

```powershell
cargo build
```

For a release build:

```powershell
cargo build --release
```

## Usage

```powershell
cargo run -- --input <input-file> --output <output-file>
```

Short flags are also available:

```powershell
cargo run -- -i <input-file> -o <output-file>
```

## Examples

Convert `.jif` to PNG:

```powershell
cargo run -- --input .\outfreefeatured.jif --output .\outfreefeatured.png
```

Convert `.jif` to `.jf` (JPEG alias output):

```powershell
cargo run -- --input .\outfreefeatured.jif --output .\outfreefeatured.jf
```

## Error Handling

The program does not panic on normal file/format failures. It prints a clear error message and exits with code `1`.

## Windows Installer

If you want to use `EsoxConvert` from the command line anywhere on Windows, install the app with the bundled Inno Setup script. The installer places the executable in your user profile and can add that folder to your `PATH`.

### Prerequisites

- Rust toolchain
- Inno Setup 6

### Build the installer

```powershell
.\build_installer.ps1
```

This script:

1. Builds `target\release\EsoxConvert.exe` if needed
2. Finds `ISCC.exe`
3. Compiles `installer\EsoxConvert.iss`
4. Writes the installer to `target\installer\EsoxConvert-Setup.exe`

### Install behavior

- Installs to `%LOCALAPPDATA%\Programs\EsoxConvert`
- Optionally appends that folder to your user `PATH`
- Creates a Start Menu shortcut

### After installation

Open a new terminal and run:

```powershell
EsoxConvert --help
```

If you chose to add it to `PATH`, the command should work from any folder.

## Project Structure

- `src/main.rs` - CLI parsing, image loading, format handling, and conversion logic
- `installer/EsoxConvert.iss` - Inno Setup script
- `build_installer.ps1` - Helper script to build the Windows installer

