# expense-cli

`expense-cli` is a Swift command-line project for turning receipt files into reviewable expense
data. It installs and runs as `expense`.

The CLI extracts receipt metadata with local OCR/text parsing, writes CSV rows for expense reports,
and standardizes receipt files into consistent semantic filenames.

The project is currently focused on a pragmatic receipt workflow:

- import one receipt or a folder of receipts
- extract vendor, date, time, receipt kind, currency, and total
- write rows to a CSV file for review
- optionally upload receipts to Dropbox and include shared links
- standardize receipt filenames in place using the extracted category, vendor, date, and time

## Requirements

- Swift 6.3
- macOS 26 or newer, as declared in `Package.swift`
- Apple PDFKit and Vision availability for PDF text extraction and image OCR
- Optional: a Dropbox access token for `--dropbox-share`

The package depends on:

- [`swift-argument-parser`](https://github.com/apple/swift-argument-parser)

## Build and Test

```sh
swift build
swift test
```

Run the CLI through Swift Package Manager:

```sh
swift run expense --help
```

## Receipt Import

Import accepts either a single receipt file or a directory:

```sh
swift run expense import path/to/receipt.pdf --output-csv expenses.csv
swift run expense import path/to/receipts --output-csv expenses.csv
```

`--output-csv` is required for normal imports. The only import mode that does not write a CSV
is `--debug-ocr`.

If the output CSV does not exist, the tool writes a header row first. If it already exists,
new rows are appended.

CSV columns:

```text
Timestamp,Merchant,Description,Category,Currency,Amount,USD Total,Receipt,Status,Error
```

Rows are sorted by detected timestamp, with undated rows placed last. A row status can be:

- `ok`: receipt parsed with a total
- `missing_total`: receipt parsed, but no total was found
- `error`: OCR, parsing, Dropbox, or file handling failed for that receipt

For non-USD receipts, `Amount` contains the detected original amount and `USD Total` is left
blank until explicit conversion support exists.

### Debug OCR

Use `--debug-ocr` on a single receipt to print recognized lines and the extracted JSON result:

```sh
swift run expense import path/to/receipt.pdf --debug-ocr
```

This is useful when adding parser support for a new receipt shape.

### Dropbox Receipt Links

With `--dropbox-share`, each receipt is uploaded to Dropbox and the CSV `Receipt` column uses
the Dropbox shared URL instead of the local path.

```sh
DROPBOX_ACCESS_TOKEN=... swift run expense import path/to/receipts \
  --output-csv expenses.csv \
  --dropbox-share
```

The default Dropbox folder is `/expense-receipts`. You can override it:

```sh
DROPBOX_ACCESS_TOKEN=... swift run expense import path/to/receipts \
  --output-csv expenses.csv \
  --dropbox-share \
  --dropbox-folder expense-reports/june
```

Folder values are normalized, so `expense-reports/june`, `/expense-reports/june`, and
`/expense-reports/june/` point to the same Dropbox folder. Dropbox uploads currently use
overwrite mode with `autorename=false`, so files with the same Dropbox path replace previous
uploads.

## Receipt Standardization

Standardize accepts a single receipt file or a directory and renames files in place:

```sh
swift run expense standardize path/to/receipts
```

Preview planned changes without moving files:

```sh
swift run expense standardize path/to/receipts --dry-run
```

Filename format:

```text
receipt_<categoryToken>_<vendorToken>_<YYYYMMDD>T<HHmm>_<hash>.<original-extension>
```

Example:

```text
receipt_groundTransport_Uber_20260319T0840_a1b2c3d4.pdf
```

Category tokens:

| Receipt kind | Filename token |
| --- | --- |
| `airline` | `airfare` |
| `hotel` | `lodging` |
| `rideshare` | `groundTransport` |
| `restaurant` | `meals` |
| `businessService` | `businessServices` |
| `unknown` | `unknownCategory` |

Missing metadata uses placeholders such as `unknownVendor`, `unknownDate`, and `unknownTime`.
The hash is the first eight hex characters of a SHA-256 digest of the receipt file contents.
The original file extension is preserved.

Before moving files, the command detects:

- batch collisions, where multiple source files would produce the same target filename
- filesystem collisions, where the target path already exists
- unchanged files, where the source already has the target filename

Colliding files are reported and left unchanged.

## Supported Receipt Coverage

The parser currently includes focused heuristics for:

- restaurants, including some Japanese receipt patterns
- rideshare receipts: Uber, Lyft, Waymo, and Zoox-style detection
- airlines: United and Southwest-style receipts
- hotels: explicit totals and initial folio charge summing
- business services: FedEx, UPS, and Staples-style detection

PDF receipts are handled through PDF text extraction. Non-PDF receipts are handled through
Apple Vision document recognition.

## Project Layout

```text
Sources/
  expense/       CLI entry point and subcommands
  ExpenseCLI/    CSV writing, Dropbox upload/linking, input discovery, filename planning
  ExpenseOCR/    OCR extraction and receipt parsing heuristics
Tests/
  expenseTests/  Unit tests for parsing, CSV output, Dropbox paths, inputs, and filename planning
```

`docs/` and `test-data/` are local-only development directories and are intentionally ignored by
Git.

## Known Limitations

- OCR and parsing are heuristic, so generated CSV rows should be reviewed before submission.
- XLSX output is planned but not implemented.
- Currency conversion is not implemented; non-USD `USD Total` values are intentionally blank.
- Dropbox sharing is token-based and uses public shared links.
- Dropbox upload paths are deterministic, so duplicate filenames can overwrite earlier uploads.

## Development Notes

Before committing changes, run:

```sh
swift test
```

Commit message conventions are documented in `CONTRIBUTING.md`.
