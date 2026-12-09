use std::fs::File;
use std::io::{self, BufReader, Read};
use std::path::Path;

use flate2::read::GzDecoder;

const TAB: u8 = b'\t';

/// Opens the export as a streaming, tab-separated reader. Files ending in `.gz` are decompressed
/// on the fly, so the multi-gigabyte export never has to be unpacked.
pub fn open(path: &Path) -> io::Result<csv::Reader<Box<dyn Read>>> {
    let file = BufReader::new(File::open(path)?);
    let source: Box<dyn Read> = if path.extension().is_some_and(|ext| ext == "gz") {
        Box::new(GzDecoder::new(file))
    } else {
        Box::new(file)
    };
    Ok(csv::ReaderBuilder::new()
        .delimiter(TAB)
        // The export has quote characters inside product names that are not field quotes.
        .quoting(false)
        // Some rows have fewer fields than the header.
        .flexible(true)
        .from_reader(source))
}
