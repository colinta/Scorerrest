import SwiftUI

/// The size of the display (or rather, of the app's window), and the radii of its bottom corners.
nonisolated struct DisplayShape: Equatable {
    var size = CGSize.zero
    var bottomLeadingRadius: CGFloat = 0
    var bottomTrailingRadius: CGFloat = 0
}

extension DisplayShape {
    /// The geometry must be that of a view that fills the display.
    nonisolated init(_ geometry: GeometryProxy) {
        self.init(
            size: geometry.size,
            bottomLeadingRadius: geometry.containerCornerInsets.bottomLeading.width,
            bottomTrailingRadius: geometry.containerCornerInsets.bottomTrailing.width
        )
    }
}

extension EnvironmentValues {
    @Entry var displayShape = DisplayShape()
}

/// The background of a key. If the key is in one of the display's bottom corners, then its outer
/// edge runs parallel to the display's edge.
struct KeyBackground: View {
    let color: Color
    let roundedEdges: HorizontalEdge.Set

    @Environment(\.displayShape) private var displayShape

    var body: some View {
        GeometryReader { geometry in
            let frame = geometry.frame(in: .global)
            let isLeading = frame.midX < displayShape.size.width / 2
            let displayRadius = isLeading ? displayShape.bottomLeadingRadius : displayShape.bottomTrailingRadius
            let margin = isLeading ? frame.minX : displayShape.size.width - frame.maxX

            KeyShape(
                roundedEdges: roundedEdges,
                contourEdge: isLeading ? .leading : .trailing,
                contourRadius: displayRadius - margin,
                contourCenterY: displayShape.size.height - displayRadius - frame.minY
            )
            .fill(color)
        }
    }
}

nonisolated struct KeyShape: Shape {
    let roundedEdges: HorizontalEdge.Set
    /// The edge that is nearest to the side of the display.
    let contourEdge: HorizontalEdge
    /// The display's corner radius, less the space between the key and the side of the display. This
    /// makes an arc with the same center as the display's corner.
    let contourRadius: CGFloat
    /// Where the display's corner begins to curve, relative to the top of the key.
    var contourCenterY: CGFloat

    /// Animates the contour away as the key moves out of the corner.
    var animatableData: CGFloat {
        get { contourCenterY }
        set { contourCenterY = newValue }
    }

    func path(in rect: CGRect) -> Path {
        contouredPath(in: rect) ?? roundedPath(in: rect)
    }

    private func roundedPath(in rect: CGRect) -> Path {
        let leading = roundedEdges.contains(.leading) ? Metrics.cornerRadius : 0
        let trailing = roundedEdges.contains(.trailing) ? Metrics.cornerRadius : 0
        return UnevenRoundedRectangle(
            topLeadingRadius: leading,
            bottomLeadingRadius: leading,
            bottomTrailingRadius: trailing,
            topTrailingRadius: trailing
        )
        .path(in: rect)
    }

    /// Returns nil if the key isn't in the curved part of the display.
    private func contouredPath(in rect: CGRect) -> Path? {
        let radius = Metrics.cornerRadius
        // The contour meets the bottom of the key with a corner of the usual radius, which is
        // tangent to both of them.
        let cornerY = rect.height - radius
        let rise = cornerY - contourCenterY
        let reach = contourRadius - radius
        guard roundedEdges == .all, contourCenterY >= radius, rise > 0, reach > rise else { return nil }

        let center = CGPoint(x: contourRadius, y: contourCenterY)
        let corner = CGPoint(x: contourRadius - (reach * reach - rise * rise).squareRoot(), y: cornerY)
        guard corner.x < rect.width - radius else { return nil }
        let tangent = Angle(radians: atan2(corner.y - center.y, corner.x - center.x))

        // Drawn for the leading edge, starting from the top and going clockwise.
        var path = Path()
        path.addArc(
            center: CGPoint(x: radius, y: radius), radius: radius,
            startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false
        )
        path.addArc(
            center: CGPoint(x: rect.width - radius, y: radius), radius: radius,
            startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false
        )
        path.addArc(
            center: CGPoint(x: rect.width - radius, y: cornerY), radius: radius,
            startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
        )
        path.addArc(
            center: corner, radius: radius,
            startAngle: .degrees(90), endAngle: tangent, clockwise: false
        )
        path.addArc(
            center: center, radius: contourRadius,
            startAngle: tangent, endAngle: .degrees(180), clockwise: false
        )
        path.closeSubpath()

        if contourEdge == .trailing {
            path = path.applying(CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: rect.width, ty: 0))
        }
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}
