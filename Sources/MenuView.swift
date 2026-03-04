import AppKit

class MenuView: NSView {
    var page: MenuPage = MenuPage(title: nil, items: [], parentIndex: nil) {
        didSet { needsDisplay = true }
    }

    private let font: NSFont
    private let titleFont: NSFont
    private let bgColor: NSColor
    private let textColor: NSColor
    private let borderColor: NSColor
    private let cornerRadius: CGFloat = 10
    private let padding: CGFloat = 15
    private let borderWidth: CGFloat = 2
    private let separator = " → "
    private let columnPadding: CGFloat = 25

    init(style: StyleConfig? = nil) {
        let size = style?.font_size ?? 14
        if let family = style?.font_family {
            font = NSFont(name: family, size: size) ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
            titleFont = NSFont(name: family, size: size)?.bold ?? NSFont.monospacedSystemFont(ofSize: size, weight: .bold)
        } else {
            font = NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
            titleFont = NSFont.monospacedSystemFont(ofSize: size, weight: .bold)
        }
        let opacity = style?.opacity ?? 0.85
        bgColor = Self.parseHex(style?.background, fallback: NSColor(red: 0x28/255, green: 0x28/255, blue: 0x28/255, alpha: 1.0))
            .withAlphaComponent(opacity)
        textColor = Self.parseHex(style?.text, fallback: NSColor(red: 0xfb/255, green: 0xf1/255, blue: 0xc7/255, alpha: 1.0))
        borderColor = Self.parseHex(style?.border, fallback: NSColor(red: 0x8e/255, green: 0xc0/255, blue: 0x7c/255, alpha: 1.0))
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { fatalError() }

    private static func parseHex(_ hex: String?, fallback: NSColor) -> NSColor {
        guard var h = hex else { return fallback }
        h = h.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard h.count == 6, let val = UInt64(h, radix: 16) else { return fallback }
        let r = CGFloat((val >> 16) & 0xFF) / 255
        let g = CGFloat((val >> 8) & 0xFF) / 255
        let b = CGFloat(val & 0xFF) / 255
        return NSColor(red: r, green: g, blue: b, alpha: 1.0)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let rect = bounds.insetBy(dx: borderWidth / 2, dy: borderWidth / 2)
        let path = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)

        bgColor.setFill()
        path.fill()

        borderColor.setStroke()
        path.lineWidth = borderWidth
        path.stroke()

        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: textColor,
        ]

        // Measure key column width
        var maxKeyWidth: CGFloat = 0
        for item in page.items {
            let keySize = (item.key as NSString).size(withAttributes: attrs)
            maxKeyWidth = max(maxKeyWidth, keySize.width)
        }

        let lineHeight = font.ascender - font.descender + font.leading + 4
        var y = bounds.height - padding - lineHeight

        // Draw title if present
        if let title = page.title {
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: titleFont,
                .foregroundColor: borderColor,
            ]
            (title as NSString).draw(at: NSPoint(x: padding, y: y), withAttributes: titleAttrs)
            y -= lineHeight + 4
        }

        for item in page.items {
            let keyStr = item.key
            let descStr = separator + item.desc

            (keyStr as NSString).draw(at: NSPoint(x: padding, y: y), withAttributes: attrs)
            (descStr as NSString).draw(at: NSPoint(x: padding + maxKeyWidth, y: y), withAttributes: attrs)

            y -= lineHeight
        }
    }

    func calculateSize(for page: MenuPage) -> NSSize {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: textColor,
        ]

        var maxKeyWidth: CGFloat = 0
        var maxDescWidth: CGFloat = 0

        for item in page.items {
            let keySize = (item.key as NSString).size(withAttributes: attrs)
            let descSize = ((separator + item.desc) as NSString).size(withAttributes: attrs)
            maxKeyWidth = max(maxKeyWidth, keySize.width)
            maxDescWidth = max(maxDescWidth, descSize.width)
        }

        let lineHeight = font.ascender - font.descender + font.leading + 4
        var rows = CGFloat(page.items.count)
        if page.title != nil { rows += 1.3 }

        let width = padding * 2 + maxKeyWidth + maxDescWidth + columnPadding
        let height = padding * 2 + lineHeight * rows

        return NSSize(width: ceil(width), height: ceil(height))
    }
}

private extension NSFont {
    var bold: NSFont? {
        let descriptor = fontDescriptor.withSymbolicTraits(.bold)
        return NSFont(descriptor: descriptor, size: pointSize)
    }
}
