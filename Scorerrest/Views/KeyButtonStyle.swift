import SwiftUI

/// The flat, colored keys used for all of the app's controls.
struct KeyButtonStyle: ButtonStyle {
    struct Palette {
        let normal: Color
        let pressed: Color

        static let gray = Palette(normal: Color(hex: 0x8E8B8F), pressed: Color(hex: 0xA6A6A6))
        static let green = Palette(normal: Color(hex: 0x70B304), pressed: Color(hex: 0x7EE10A))
        static let red = Palette(normal: Color(hex: 0xC82A04), pressed: Color(hex: 0xFC1D0A))
        static let darkRed = Palette(normal: Color(hex: 0xA12403), pressed: Color(hex: 0xBF1B08))
        static let blue = Palette(normal: Color(hex: 0x2895F3), pressed: Color(hex: 0x4AA0FF))
        static let darkBlue = Palette(normal: Color(hex: 0x227ECA), pressed: Color(hex: 0x2382EE))
    }

    nonisolated static let defaultSize = CGSize(width: 45, height: 40)

    let palette: Palette
    var size = Self.defaultSize
    var roundedEdges: HorizontalEdge.Set = .all

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.display)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(.white.opacity(isEnabled ? 1 : 0.5))
            .frame(width: size.width, height: size.height)
            .background {
                KeyBackground(
                    color: configuration.isPressed ? palette.pressed : palette.normal,
                    roundedEdges: roundedEdges
                )
            }
            .contentShape(.rect)
    }
}

extension ButtonStyle where Self == KeyButtonStyle {
    static func key(
        _ palette: KeyButtonStyle.Palette,
        size: CGSize = KeyButtonStyle.defaultSize,
        roundedEdges: HorizontalEdge.Set = .all
    ) -> KeyButtonStyle {
        KeyButtonStyle(palette: palette, size: size, roundedEdges: roundedEdges)
    }
}
