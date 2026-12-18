import SwiftUI

nonisolated enum Metrics {
    static let spacing: CGFloat = 5
    static let cornerRadius: CGFloat = 5
    static let playerSize = CGSize(width: 90, height: 50)
    static let lineHeight: CGFloat = 30
    static let controlsMaxWidth: CGFloat = 400
}

extension Font {
    static let display = Font.custom("HelveticaNeue-Light", size: 20, relativeTo: .title3)
    static let tally = Font.custom("HelveticaNeue-Light", size: 14, relativeTo: .subheadline)
}

extension Color {
    static let paper = Color(hex: 0xFEFEFE)
    static let paperLine = Color(hex: 0xE4EAF5)
    static let playerHighlight = Color(hex: 0xFFFF00)
    static let digitOn = Color.black
    static let digitOff = Color(hex: 0xF2F3F3)

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
