import Foundation
import PDFKit
import UIKit
import Vision

enum VisionOCRService {
    static func extractText(from image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else { return "" }
        return try await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLanguages = ["it-IT", "en-US"]
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try handler.perform([request])

            let observations = request.results ?? []
            return observations
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: "\n")
        }.value
    }

    static func extractText(fromPDFData data: Data) async -> String {
        guard let document = PDFDocument(data: data) else { return "" }
        if let directText = document.string?.trimmingCharacters(in: .whitespacesAndNewlines),
           directText.count >= 40 {
            return directText
        }

        // Fallback OCR per PDF scansionati
        var combined: [String] = []
        let pageLimit = min(document.pageCount, 6)
        for index in 0..<pageLimit {
            guard let page = document.page(at: index) else { continue }
            let bounds = page.bounds(for: .mediaBox)
            let scale: CGFloat = 2.0
            let size = CGSize(width: max(bounds.width * scale, 100), height: max(bounds.height * scale, 100))
            let renderer = UIGraphicsImageRenderer(size: size)
            let rendered = renderer.image { ctx in
                UIColor.white.setFill()
                ctx.fill(CGRect(origin: .zero, size: size))
                ctx.cgContext.translateBy(x: 0, y: size.height)
                ctx.cgContext.scaleBy(x: scale, y: -scale)
                page.draw(with: .mediaBox, to: ctx.cgContext)
            }
            if let pageText = try? await extractText(from: rendered), !pageText.isEmpty {
                combined.append(pageText)
            }
        }
        return combined.joined(separator: "\n")
    }
}
