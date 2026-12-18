import SwiftUI

/// A calculator-style, seven segment display.
struct DigitDisplay: View {
    let value: Int
    var minimumLength = 3

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(characters.enumerated()), id: \.offset) { _, character in
                ZStack {
                    SevenSegmentShape(segments: .all).fill(Color.digitOff)
                    SevenSegmentShape(segments: Segments(character)).fill(Color.digitOn)
                }
                .frame(width: 24, height: 35)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Next score")
        .accessibilityValue(value.formatted())
    }

    private var characters: [Character] {
        let text = String(value)
        return Array(String(repeating: " ", count: max(0, minimumLength - text.count)) + text)
    }
}

nonisolated struct Segments: OptionSet {
    let rawValue: UInt8

    static let top = Segments(rawValue: 1 << 0)
    static let topLeft = Segments(rawValue: 1 << 1)
    static let topRight = Segments(rawValue: 1 << 2)
    static let middle = Segments(rawValue: 1 << 3)
    static let bottomLeft = Segments(rawValue: 1 << 4)
    static let bottomRight = Segments(rawValue: 1 << 5)
    static let bottom = Segments(rawValue: 1 << 6)
    static let all = Segments(rawValue: 0b111_1111)
}

nonisolated extension Segments {
    init(_ character: Character) {
        self = switch character {
        case "0": [.top, .topLeft, .topRight, .bottomLeft, .bottomRight, .bottom]
        case "1": [.topRight, .bottomRight]
        case "2": [.top, .topRight, .middle, .bottomLeft, .bottom]
        case "3": [.top, .topRight, .middle, .bottomRight, .bottom]
        case "4": [.topLeft, .topRight, .middle, .bottomRight]
        case "5": [.top, .topLeft, .middle, .bottomRight, .bottom]
        case "6": [.top, .topLeft, .middle, .bottomLeft, .bottomRight, .bottom]
        case "7": [.top, .topRight, .bottomRight]
        case "8": .all
        case "9": [.top, .topLeft, .topRight, .middle, .bottomRight, .bottom]
        case "-": .middle
        default: []
        }
    }
}

nonisolated private struct SevenSegmentShape: Shape {
    let segments: Segments

    func path(in rect: CGRect) -> Path {
        let width: CGFloat = 18.5
        let height: CGFloat = 33.5
        let thickness: CGFloat = 3.8
        let gap: CGFloat = 0.4
        let slant: CGFloat = 0.08
        let middle = height / 2
        let half = thickness / 2

        var path = Path()
        func add(_ segment: Segments, _ points: [(x: CGFloat, y: CGFloat)]) {
            guard segments.contains(segment) else { return }
            path.addLines(points.map { CGPoint(x: $0.x, y: $0.y) })
            path.closeSubpath()
        }

        let top: [(x: CGFloat, y: CGFloat)] = [
            (gap, 0), (width - gap, 0),
            (width - thickness - gap, thickness), (thickness + gap, thickness),
        ]
        let topLeft: [(x: CGFloat, y: CGFloat)] = [
            (0, gap), (thickness, thickness + gap),
            (thickness, middle - half - gap), (half, middle - gap), (0, middle - half - gap),
        ]
        add(.top, top)
        add(.topLeft, topLeft)
        add(.topRight, topLeft.map { (width - $0.x, $0.y) })
        add(.middle, [
            (half + gap, middle), (thickness + gap, middle - half), (width - thickness - gap, middle - half),
            (width - half - gap, middle), (width - thickness - gap, middle + half), (thickness + gap, middle + half),
        ])
        add(.bottomLeft, topLeft.map { ($0.x, height - $0.y) })
        add(.bottomRight, topLeft.map { (width - $0.x, height - $0.y) })
        add(.bottom, top.map { ($0.x, height - $0.y) })

        return path
            .applying(CGAffineTransform(a: 1, b: 0, c: -slant, d: 1, tx: slant * height, ty: 0))
            .offsetBy(
                dx: rect.midX - (width + slant * height) / 2,
                dy: rect.midY - height / 2
            )
    }
}

#Preview {
    VStack {
        DigitDisplay(value: 0)
        DigitDisplay(value: -45)
        DigitDisplay(value: 1_236_789)
    }
}
