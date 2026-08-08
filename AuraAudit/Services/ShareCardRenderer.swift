import UIKit

@MainActor
struct ShareCardRenderer {
    let size = CGSize(width: 1080, height: 1920)

    func render(result: AuraAuditResult) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true

        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let rect = CGRect(origin: .zero, size: size)
            drawBackground(in: rect, result: result, context: context.cgContext)
            drawOrb(result: result, context: context.cgContext)
            drawContent(in: rect, result: result, context: context.cgContext)
        }
    }

    private func drawBackground(in rect: CGRect, result: AuraAuditResult, context: CGContext) {
        let colors = normalizedPalette(result).map { $0.uiColor.cgColor } as CFArray
        let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: [0.0, 0.46, 1.0]
        )

        if let gradient {
            context.drawLinearGradient(
                gradient,
                start: CGPoint(x: rect.minX, y: rect.minY),
                end: CGPoint(x: rect.maxX, y: rect.maxY),
                options: []
            )
        }

        UIColor(red: 0.025, green: 0.025, blue: 0.055, alpha: 0.66).setFill()
        context.fill(rect)

        context.saveGState()
        context.setBlendMode(.screen)
        normalizedPalette(result).enumerated().forEach { index, color in
            let positions = [
                CGRect(x: 660, y: -160, width: 600, height: 600),
                CGRect(x: -260, y: 780, width: 620, height: 620),
                CGRect(x: 650, y: 1430, width: 540, height: 540)
            ]
            color.uiColor.withAlphaComponent(0.18).setFill()
            context.fillEllipse(in: positions[index])
        }
        context.restoreGState()
    }

    private func drawOrb(result: AuraAuditResult, context: CGContext) {
        let palette = normalizedPalette(result)
        let center = CGPoint(x: size.width / 2, y: 430)

        context.saveGState()
        context.setLineWidth(10)
        palette[2].uiColor.withAlphaComponent(0.55).setStroke()
        context.strokeEllipse(in: CGRect(x: center.x - 220, y: center.y - 220, width: 440, height: 440))

        palette[0].uiColor.withAlphaComponent(0.23).setFill()
        context.fillEllipse(in: CGRect(x: center.x - 192, y: center.y - 192, width: 384, height: 384))
        palette[1].uiColor.withAlphaComponent(0.72).setFill()
        context.fillEllipse(in: CGRect(x: center.x - 142, y: center.y - 142, width: 284, height: 284))

        UIColor.white.withAlphaComponent(0.70).setStroke()
        context.setLineWidth(5)
        context.strokeEllipse(in: CGRect(x: center.x - 94, y: center.y - 94, width: 188, height: 188))

        draw(
            "✦",
            in: CGRect(x: center.x - 70, y: center.y - 78, width: 140, height: 150),
            font: .systemFont(ofSize: 104, weight: .medium),
            color: .white,
            alignment: .center
        )
        context.restoreGState()
    }

    private func drawContent(in rect: CGRect, result: AuraAuditResult, context: CGContext) {
        let margin: CGFloat = 82

        drawBrandPill(context: context)

        draw(
            "YOUR AURA CAME BACK AS",
            in: CGRect(x: margin, y: 670, width: rect.width - margin * 2, height: 52),
            font: .systemFont(ofSize: 28, weight: .bold),
            color: normalizedPalette(result)[2].uiColor,
            alignment: .center
        )

        draw(
            result.title,
            in: CGRect(x: margin, y: 730, width: rect.width - margin * 2, height: 250),
            font: .systemFont(ofSize: 82, weight: .black),
            color: .white,
            alignment: .center,
            lineSpacing: 2
        )

        draw(
            result.subtitle,
            in: CGRect(x: margin + 38, y: 990, width: rect.width - (margin + 38) * 2, height: 150),
            font: .systemFont(ofSize: 36, weight: .semibold),
            color: .white.withAlphaComponent(0.82),
            alignment: .center,
            lineSpacing: 10
        )

        drawSignalPanel(result: result, context: context)
        drawQuestPanel(result: result, context: context)

        draw(
            result.sharePrompt,
            in: CGRect(x: margin, y: 1740, width: rect.width - margin * 2, height: 62),
            font: .systemFont(ofSize: 29, weight: .bold),
            color: .white.withAlphaComponent(0.86),
            alignment: .center
        )

        draw(
            "Fictional entertainment only · auraaudit",
            in: CGRect(x: margin, y: 1822, width: rect.width - margin * 2, height: 42),
            font: .systemFont(ofSize: 21, weight: .medium),
            color: .white.withAlphaComponent(0.54),
            alignment: .center
        )
    }

    private func drawBrandPill(context: CGContext) {
        let pill = CGRect(x: 372, y: 92, width: 336, height: 82)
        let path = UIBezierPath(roundedRect: pill, cornerRadius: 41)
        UIColor(red: 0.04, green: 0.04, blue: 0.08, alpha: 0.66).setFill()
        path.fill()
        UIColor.white.withAlphaComponent(0.16).setStroke()
        path.lineWidth = 2
        path.stroke()

        draw(
            "✦  AURA AUDIT",
            in: CGRect(x: pill.minX, y: pill.minY + 21, width: pill.width, height: 40),
            font: .systemFont(ofSize: 29, weight: .black),
            color: .white,
            alignment: .center
        )
    }

    private func drawSignalPanel(result: AuraAuditResult, context: CGContext) {
        let panel = CGRect(x: 76, y: 1170, width: 928, height: 300)
        let path = UIBezierPath(roundedRect: panel, cornerRadius: 40)
        UIColor(red: 0.04, green: 0.04, blue: 0.08, alpha: 0.74).setFill()
        path.fill()
        UIColor.white.withAlphaComponent(0.14).setStroke()
        path.lineWidth = 2
        path.stroke()

        let signals = result.signals.prefix(3)
        for (index, signal) in signals.enumerated() {
            let y = 1202 + CGFloat(index) * 86
            normalizedPalette(result)[index].uiColor.setFill()
            context.fillEllipse(in: CGRect(x: 118, y: y + 13, width: 20, height: 20))
            draw(
                signal,
                in: CGRect(x: 166, y: y, width: 780, height: 68),
                font: .systemFont(ofSize: 31, weight: .semibold),
                color: .white,
                alignment: .left,
                lineSpacing: 3
            )
        }
    }

    private func drawQuestPanel(result: AuraAuditResult, context: CGContext) {
        let panel = CGRect(x: 76, y: 1500, width: 928, height: 188)
        let path = UIBezierPath(roundedRect: panel, cornerRadius: 40)
        normalizedPalette(result)[1].uiColor.withAlphaComponent(0.20).setFill()
        path.fill()
        normalizedPalette(result)[1].uiColor.withAlphaComponent(0.58).setStroke()
        path.lineWidth = 2
        path.stroke()

        draw(
            "TODAY’S SIDE QUEST",
            in: CGRect(x: 122, y: 1532, width: 836, height: 36),
            font: .systemFont(ofSize: 24, weight: .black),
            color: normalizedPalette(result)[1].uiColor,
            alignment: .left
        )

        draw(
            result.dailyQuest,
            in: CGRect(x: 122, y: 1580, width: 836, height: 80),
            font: .systemFont(ofSize: 33, weight: .bold),
            color: .white,
            alignment: .left,
            lineSpacing: 5
        )
    }

    private func normalizedPalette(_ result: AuraAuditResult) -> [AuraPaletteColor] {
        guard result.palette.count >= 3 else { return AuraAuditResult.fixture.palette }
        return Array(result.palette.prefix(3))
    }

    private func draw(
        _ text: String,
        in rect: CGRect,
        font: UIFont,
        color: UIColor,
        alignment: NSTextAlignment,
        lineSpacing: CGFloat = 6
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byWordWrapping
        paragraph.lineSpacing = lineSpacing

        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ]

        text.draw(
            with: rect,
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes,
            context: nil
        )
    }
}
