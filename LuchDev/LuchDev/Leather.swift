import SwiftUI

/// The leather of the wallet, the printer and the holder.
enum Dye: String, CaseIterable, Identifiable {
    case ocean = "Ocean", cognac = "Cognac", espresso = "Espresso", black = "Black"
    var id: Self { self }
    var back: ImageResource { switch self { case .ocean: .backOcean; case .cognac: .backCognac; case .espresso: .backEspresso; case .black: .backBlack } }
    var pocket: ImageResource { switch self { case .ocean: .pocketOcean; case .cognac: .pocketCognac; case .espresso: .pocketEspresso; case .black: .pocketBlack } }
    var panel: ImageResource { switch self { case .ocean: .panelOcean; case .cognac: .panelCognac; case .espresso: .panelEspresso; case .black: .panelBlack } }
    var strap: ImageResource { switch self { case .ocean: .strapOcean; case .cognac: .strapCognac; case .espresso: .strapEspresso; case .black: .strapBlack } }
}

extension EnvironmentValues {
    @Entry var dye = Dye.ocean
    /// The amounts are hidden on every screen.
    @Entry var isHidden = false
}

/// The mark of luch.dev: two eyes and a smile, drawn in a square of 32 with a line of 1.5.
struct Mark: View {
    var size: CGFloat = 32
    var body: some View { MarkShape().stroke(style: StrokeStyle(lineWidth: size * 1.5 / 32, lineCap: .round, lineJoin: .round)).frame(width: size, height: size).accessibilityHidden(true) }
}
private nonisolated struct MarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for eye in [CGPoint(x: 8.66, y: 12.89), CGPoint(x: 18.21, y: 9.54)] {
            path.addPath(Path(roundedRect: CGRect(x: -2.945, y: -5.522, width: 5.89, height: 11.044), cornerRadius: 2.945), transform: CGAffineTransform(translationX: eye.x, y: eye.y).rotated(by: -19.04 * .pi / 180))
        }
        path.move(to: CGPoint(x: 21.63, y: 18.37))
        for (a, b, end) in [
            ((22.21, 17.74), (22.85, 17.37), (23.68, 17.43)), ((25.39, 17.54), (26.45, 19.46), (25.60, 20.97)), ((25.30, 21.50), (24.72, 22.12), (24.07, 22.69)), ((23.40, 23.27), (22.61, 23.86), (21.81, 24.33)),
            ((19.35, 25.80), (16.26, 26.49), (13.40, 26.21)), ((11.98, 26.07), (11.04, 25.86), (10.48, 25.03)), ((9.60, 23.72), (10.14, 21.92), (11.65, 21.40)), ((11.86, 21.33), (12.06, 21.28), (12.33, 21.28)),
            ((12.56, 21.28), (12.82, 21.31), (13.13, 21.36)), ((16.35, 21.86), (19.39, 20.79), (21.63, 18.37)),
        ] { path.addCurve(to: CGPoint(x: end.0, y: end.1), control1: CGPoint(x: a.0, y: a.1), control2: CGPoint(x: b.0, y: b.1)) }
        path.closeSubpath()
        return path.applying(CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: rect.width / 32, y: rect.height / 32))
    }
}

extension View {
    /// Stamped in foil of the color of the thread.
    func foil() -> some View { foregroundStyle(Color(red: 1, green: 0.98, blue: 0.95).opacity(0.84)).shadow(color: .black.opacity(0.45), radius: 0.5, y: 1) }
    /// Pressed into the leather: the shade falls from the upper edge, the lower one takes the light.
    func pressed(in shape: some InsettableShape) -> some View {
        background(Color(red: 0.12, green: 0.05, blue: 0).opacity(0.26).shadow(.inner(color: .black.opacity(0.5), radius: 1.5, y: 1.5)), in: shape)
            .overlay { shape.strokeBorder(.linearGradient(colors: [.clear, .white.opacity(0.24)], startPoint: .center, endPoint: .bottom), lineWidth: 0.7) }
            .contentShape(shape)
    }
    /// The object is drawn at one size, so its words stay within it.
    func objectType() -> some View { dynamicTypeSize(...DynamicTypeSize.xLarge) }
}
