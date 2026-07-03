import Foundation
import PDFKit
import Vision

extension ReceiptOCR {
    public static func extractReceiptLines(from url: URL) async throws
        -> [RecognizedReceiptLine]
    {
        if url.pathExtension.lowercased() == "pdf" {
            return try await extractPDFReceiptLines(from: url)
        } else {
            return try await recognizeReceiptLines(from: url)
        }
    }

    public static func extractPDFReceiptLines(from url: URL) async throws
        -> [RecognizedReceiptLine]
    {
        guard let document = PDFDocument(url: url) else {
            return []
        }

        var lines: [RecognizedReceiptLine] = []
        for pageIndex in 0..<document.pageCount {
            guard let page = document.page(at: pageIndex),
                let text = page.string
            else {
                continue
            }
            let pageLines =
                text
                .split(whereSeparator: \.isNewline)
                .map { rawline in
                    RecognizedReceiptLine(
                        text: String(rawline).trimmingCharacters(in: .whitespacesAndNewlines),
                        confidence: 1.0
                    )
                }
                .filter { !$0.text.isEmpty }
            lines.append(contentsOf: pageLines)
        }
        return lines
    }

    public static func recognizeReceiptLines(from imageURL: URL) async throws
        -> [RecognizedReceiptLine]
    {
        var request = RecognizeDocumentsRequest()

        request.textRecognitionOptions.automaticallyDetectLanguage = true
        request.textRecognitionOptions.useLanguageCorrection = true
        request.textRecognitionOptions.maximumCandidateCount = 1
        request.barcodeDetectionOptions.enabled = false

        let observations = try await request.perform(on: imageURL)

        return observations.flatMap { observation in
            observation.document.text.lines.compactMap { line in
                guard let candidate = line.topCandidates(1).first else { return nil }
                return RecognizedReceiptLine(
                    text: candidate.string,
                    confidence: candidate.confidence
                )
            }
        }
    }
}
