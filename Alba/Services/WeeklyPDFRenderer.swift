import Foundation
import UIKit

enum WeeklyPDFRenderer {
    static func renderPDF(protocolData: WeeklyProtocolData) -> Data {
        let pageSize = CGSize(width: 595.2, height: 841.8) // A4
        let pageRect = CGRect(origin: .zero, size: pageSize)
        let margin: CGFloat = 38
        let contentWidth = pageSize.width - margin * 2

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextTitle as String: "Alba - Protocollo Settimanale",
            kCGPDFContextCreator as String: "Alba Benessere Olistico"
        ]

        let bgCream = UIColor(red: 246 / 255, green: 241 / 255, blue: 233 / 255, alpha: 1)
        let cardPaper = UIColor(red: 250 / 255, green: 247 / 255, blue: 242 / 255, alpha: 1)
        let sandFill = UIColor(red: 237 / 255, green: 228 / 255, blue: 211 / 255, alpha: 1)
        let borderSand = UIColor(red: 223 / 255, green: 213 / 255, blue: 197 / 255, alpha: 1)
        let cocoaText = UIColor(red: 62 / 255, green: 50 / 255, blue: 43 / 255, alpha: 1)
        let mutedText = UIColor(red: 111 / 255, green: 94 / 255, blue: 83 / 255, alpha: 1)
        let sageGreen = UIColor(red: 107 / 255, green: 132 / 255, blue: 107 / 255, alpha: 1)
        let oliveStatus = UIColor(red: 116 / 255, green: 139 / 255, blue: 98 / 255, alpha: 1)
        let ochreStatus = UIColor(red: 199 / 255, green: 154 / 255, blue: 75 / 255, alpha: 1)
        let terracottaStatus = UIColor(red: 184 / 255, green: 97 / 255, blue: 74 / 255, alpha: 1)

        func serifFont(_ size: CGFloat, bold: Bool = false) -> UIFont {
            let base = UIFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular)
            if let desc = base.fontDescriptor.withDesign(.serif) {
                return UIFont(descriptor: desc, size: size)
            }
            return base
        }

        func sansFont(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
            UIFont.systemFont(ofSize: size, weight: weight)
        }

        var pageNumber = 0
        func beginStyledPage(_ context: UIGraphicsPDFRendererContext) -> CGFloat {
            context.beginPage()
            pageNumber += 1
            let cg = context.cgContext
            bgCream.setFill()
            cg.fill(pageRect)

            // Accento caldo superiore
            sandFill.setFill()
            cg.fill(CGRect(x: 0, y: 0, width: pageSize.width, height: 10))
            return margin
        }

        func drawFooter(_ context: UIGraphicsPDFRendererContext) {
            let footerY = pageSize.height - 34
            let disclaimer = "Alba · Documento informativo di benessere personale. Non sostituisce parere o diagnosi medica."
            let attrs: [NSAttributedString.Key: Any] = [
                .font: sansFont(8.5),
                .foregroundColor: mutedText
            ]
            disclaimer.draw(at: CGPoint(x: margin, y: footerY), withAttributes: attrs)
            let pText = "Pag. \(pageNumber)"
            let pSize = (pText as NSString).size(withAttributes: attrs)
            pText.draw(at: CGPoint(x: pageSize.width - margin - pSize.width, y: footerY), withAttributes: attrs)
        }

        func textHeight(_ text: String, width: CGFloat, font: UIFont) -> CGFloat {
            let rect = (text as NSString).boundingRect(
                with: CGSize(width: width, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: [.font: font],
                context: nil
            )
            return ceil(rect.height)
        }

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        return renderer.pdfData { context in
            var y = beginStyledPage(context)

            // Intestazione Editoriale
            let brandAttrs: [NSAttributedString.Key: Any] = [
                .font: sansFont(10, weight: .semibold),
                .foregroundColor: sageGreen
            ]
            "ALBA · PROTOCOLLO SETTIMANALE DI BENESSERE".draw(at: CGPoint(x: margin, y: y), withAttributes: brandAttrs)
            y += 16

            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: serifFont(24, bold: true),
                .foregroundColor: cocoaText
            ]
            "Il tuo equilibrio, \(protocolData.userName)".draw(at: CGPoint(x: margin, y: y), withAttributes: titleAttrs)
            y += 32

            let periodStr = "Settimana \(protocolData.weekStart.italianShortDate) – \(protocolData.weekEnd.italianShortDate) · Profilo \(protocolData.sex.label) · Albero: \(protocolData.treeStageTitle) (+\(protocolData.weeklySapEarned) linfa)"
            let periodAttrs: [NSAttributedString.Key: Any] = [
                .font: sansFont(10.5),
                .foregroundColor: mutedText
            ]
            periodStr.draw(at: CGPoint(x: margin, y: y), withAttributes: periodAttrs)
            y += 22

            // Hero Summary Card
            let heroRect = CGRect(x: margin, y: y, width: contentWidth, height: 74)
            let heroPath = UIBezierPath(roundedRect: heroRect, cornerRadius: 14)
            cardPaper.setFill()
            heroPath.fill()
            borderSand.setStroke()
            heroPath.lineWidth = 1
            heroPath.stroke()

            let scoreBadgeRect = CGRect(x: margin + 14, y: y + 14, width: 64, height: 46)
            let scorePath = UIBezierPath(roundedRect: scoreBadgeRect, cornerRadius: 10)
            sageGreen.withAlphaComponent(0.16).setFill()
            scorePath.fill()

            let scoreText = "\(protocolData.overallBalanceScore)"
            let scoreAttrs: [NSAttributedString.Key: Any] = [.font: sansFont(22, weight: .bold), .foregroundColor: sageGreen]
            let sSize = (scoreText as NSString).size(withAttributes: scoreAttrs)
            scoreText.draw(at: CGPoint(x: scoreBadgeRect.midX - sSize.width / 2, y: scoreBadgeRect.minY + 6), withAttributes: scoreAttrs)
            let subScoreAttrs: [NSAttributedString.Key: Any] = [.font: sansFont(8.5, weight: .semibold), .foregroundColor: mutedText]
            "/ 100".draw(at: CGPoint(x: scoreBadgeRect.midX - 11, y: scoreBadgeRect.minY + 31), withAttributes: subScoreAttrs)

            let headlineRect = CGRect(x: scoreBadgeRect.maxX + 14, y: y + 16, width: contentWidth - 104, height: 48)
            (protocolData.headline as NSString).draw(
                in: headlineRect,
                withAttributes: [.font: serifFont(13.5, bold: false), .foregroundColor: cocoaText]
            )
            y += 90

            // Sezioni per ambito
            for section in protocolData.sections {
                let innerW = contentWidth - 28
                let bodyFont = sansFont(10)
                let boldFont = sansFont(10, weight: .semibold)

                let blocks: [(String, String)] = [
                    ("Come sei messo:", section.currentState),
                    ("Progressi:", section.progressNote),
                    ("Da migliorare:", section.focusToImprove),
                    ("Piano prossima settimana:", section.nextWeekPlan),
                    ("Esempi pratici & prodotti:", section.exampleProducts.joined(separator: " · "))
                ]

                var contentH: CGFloat = 36 // Header
                for (label, txt) in blocks {
                    contentH += textHeight("\(label) \(txt)", width: innerW, font: bodyFont) + 6
                }
                let cardHeight = contentH + 16

                if y + cardHeight > pageSize.height - 56 {
                    drawFooter(context)
                    y = beginStyledPage(context)
                }

                let cardRect = CGRect(x: margin, y: y, width: contentWidth, height: cardHeight)
                let cardPath = UIBezierPath(roundedRect: cardRect, cornerRadius: 12)
                cardPaper.setFill()
                cardPath.fill()
                borderSand.setStroke()
                cardPath.lineWidth = 1
                cardPath.stroke()

                // Titolo sezione + punteggio
                let secTitleAttrs: [NSAttributedString.Key: Any] = [
                    .font: serifFont(14, bold: true),
                    .foregroundColor: cocoaText
                ]
                section.areaTitle.draw(at: CGPoint(x: margin + 14, y: y + 12), withAttributes: secTitleAttrs)

                let badgeColor = section.score >= 80 ? oliveStatus : (section.score >= 62 ? ochreStatus : terracottaStatus)
                let pillStr = "\(section.score)/100"
                let pillAttrs: [NSAttributedString.Key: Any] = [.font: sansFont(10, weight: .bold), .foregroundColor: badgeColor]
                let pillW: CGFloat = 54
                let pillRect = CGRect(x: cardRect.maxX - pillW - 14, y: y + 11, width: pillW, height: 20)
                let pillPath = UIBezierPath(roundedRect: pillRect, cornerRadius: 10)
                badgeColor.withAlphaComponent(0.14).setFill()
                pillPath.fill()
                let pSz = (pillStr as NSString).size(withAttributes: pillAttrs)
                pillStr.draw(at: CGPoint(x: pillRect.midX - pSz.width / 2, y: pillRect.midY - pSz.height / 2), withAttributes: pillAttrs)

                var cursorY = y + 38
                for (label, txt) in blocks {
                    let attrStr = NSMutableAttributedString(
                        string: "\(label) ",
                        attributes: [.font: boldFont, .foregroundColor: cocoaText]
                    )
                    attrStr.append(
                        NSAttributedString(
                            string: txt,
                            attributes: [.font: bodyFont, .foregroundColor: mutedText]
                        )
                    )
                    let h = textHeight("\(label) \(txt)", width: innerW, font: bodyFont)
                    attrStr.draw(in: CGRect(x: margin + 14, y: cursorY, width: innerW, height: h + 2))
                    cursorY += h + 6
                }

                y += cardHeight + 12
            }

            drawFooter(context)
        }
    }
}
