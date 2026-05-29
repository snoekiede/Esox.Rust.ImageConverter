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

## Project Structure

- `src/main.rs` - CLI parsing, image loading, format handling, and conversion logic

