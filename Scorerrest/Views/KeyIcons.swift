import SwiftUI

/// A nearly closed circle, with an arrowhead pointing counterclockwise.
nonisolated struct RestartIcon: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addArc(
                center: CGPoint(x: 23, y: 20.5), radius: 11.5,
                startAngle: .degrees(156), endAngle: .degrees(192), clockwise: true
            )
            path.addArrowhead(tip: CGPoint(x: 11.8, y: 20), barbs: CGPoint(x: 8.3, y: 11), CGPoint(x: 19.5, y: 15.3))
        }
        .centered(in: rect)
    }
}

/// A shallow arc, with an arrowhead pointing back to the left.
nonisolated struct UndoIcon: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 34, y: 24))
            path.addCurve(
                to: CGPoint(x: 9.6, y: 25.5),
                control1: CGPoint(x: 30.5, y: 13), control2: CGPoint(x: 16.5, y: 12)
            )
            path.addArrowhead(tip: CGPoint(x: 9.6, y: 25.5), barbs: CGPoint(x: 8.7, y: 16.5), CGPoint(x: 18.5, y: 21.3))
        }
        .centered(in: rect)
    }
}

nonisolated private extension Path {
    mutating func addArrowhead(tip: CGPoint, barbs first: CGPoint, _ second: CGPoint) {
        move(to: first)
        addLine(to: tip)
        addLine(to: second)
    }

    /// The icons are drawn in the coordinates of a default-sized key.
    func centered(in rect: CGRect) -> Path {
        let size = KeyButtonStyle.defaultSize
        return offsetBy(dx: rect.midX - size.width / 2, dy: rect.midY - size.height / 2)
    }
}

extension Shape {
    func keyIcon() -> some View {
        stroke(style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
    }
}
