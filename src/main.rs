use std::path::Path;

use clap::Parser;
use image::{ImageFormat, ImageReader};

#[derive(Parser, Debug)]
#[command(version="0.1")]
#[command(about="Simple image converter written by the Code Nomad")]
struct Args {
    #[arg(short,long,help="Input file")]
    input: String,
    #[arg(short,long,help="Output file")]
    output: String,
}

fn output_format(path: &str) -> Result<ImageFormat, String> {
    let output_path = Path::new(path);

    match output_path.extension().and_then(|extension| extension.to_str()) {
        Some(extension)
            if ["jf", "jif", "jfi", "jpe", "jpg", "jpeg"]
                .iter()
                .any(|jpeg_extension| extension.eq_ignore_ascii_case(jpeg_extension)) =>
        {
            Ok(ImageFormat::Jpeg)
        }
        _ => ImageFormat::from_path(output_path)
            .map_err(|e| format!("Could not determine output format for {}: {}", path, e)),
    }
}

fn run() -> Result<(),String> {
    let args = Args::parse();

    println!("Reading input file: {}", args.input);

    let source_image = ImageReader::open(&args.input)
        .map_err(|e| format!("Could not open image file: {}", e))?
        .with_guessed_format()
        .map_err(|e| format!("Could not determine image format for {}: {}", args.input, e))?;

    let decoded_image=source_image
        .decode()
        .map_err(|e| format!("Could not decode image file: {}", e))?;

    println!("Writing to output file: {}", args.output);

    let output_format = output_format(&args.output)?;

    decoded_image
        .save_with_format(&args.output, output_format)
        .map_err(|e| format!("Could not save output file: {}", e))?;

    println!("Image saved to {}", args.output);

    Ok(())
}

fn main()  {
    if let Err(msg) = run() {
        eprintln!("{msg}");
        std::process::exit(1);
    }
}

