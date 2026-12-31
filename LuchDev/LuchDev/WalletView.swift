import SwiftUI

/// The only part of the screen that is our own: cards of satin in a pocket of cloth.
struct WalletView: View {
    let accounts: [Account]
    let balance: Cents
    let open: (Payment) -> Void
    @State private var isHidden = false
    @State private var raised: Account.ID?

    var body: some View {
        ZStack(alignment: .top) {
            WalletBack().padding(.top, 58)
            ForEach(accounts.enumerated(), id: \.element.id) { i, account in
                AccountCard(name: account.name, amount: account.amount, satin: account.satin, isHidden: isHidden, isRaised: raised == account.id) { raised = raised == account.id ? nil : account.id }
                    .padding(.horizontal, 15)
                    .offset(y: CGFloat(i) * 35)
            }
            WalletPocket()
            WalletBalance(balance: balance, isHidden: isHidden).padding(.horizontal, 48).padding(.top, 134)
            HStack {
                RoundButton(title: "Connected accounts", symbol: "cable.connector.horizontal") {}
                Spacer()
                RoundButton(title: isHidden ? "Show the balance" : "Hide the balance", symbol: isHidden ? "eye.fill" : "eye.slash.fill") { isHidden.toggle() }
            }
            .padding(.horizontal, 26)
            .padding(.top, 137)
            WalletActions(open: open).padding(.horizontal, 21).padding(.top, 219)
        }
        .frame(height: 284, alignment: .top)
        .foregroundStyle(.white)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)                 // the pocket is an object of one size
    }
}

private struct WalletBack: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 40, style: .continuous)
        Image(.cloth).resizable()
            .clipShape(shape)
            .overlay { shape.strokeBorder(.linearGradient(colors: [.white.opacity(0.35), .clear], startPoint: .top, endPoint: .center), lineWidth: 1) }
            .background { shape.fill(Color(red: 38 / 255, green: 104 / 255, blue: 128 / 255)).padding(8).shadow(color: Color(red: 38 / 255, green: 104 / 255, blue: 128 / 255).opacity(0.26), radius: 12, y: 10) }
            .accessibilityHidden(true)
    }
}

private struct AccountCard: View {
    let name: String
    let amount: Cents
    let satin: ImageResource
    let isHidden: Bool
    let isRaised: Bool
    let tap: () -> Void

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20, style: .continuous)
        Button(action: tap) {
            HStack {
                Text(name)
                Spacer()
                Text(isHidden ? "$ ••••" : amount.money).fontWeight(.semibold).monospacedDigit().contentTransition(.numericText())
            }
            .font(.subheadline)
            .line(20)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 120, maxHeight: 120, alignment: .top)
            .background { Image(satin).resizable() }
            .clipShape(shape)
            .overlay { shape.strokeBorder(.linearGradient(colors: [.white.opacity(0.3), .clear], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.2)), lineWidth: 1) }
            .shadow(color: .black.opacity(0.14), radius: 2.5, y: -1)
        }
        .buttonStyle(.plain)
        .offset(y: isRaised ? -14 : 0)
        .animation(.bouncy, value: isRaised)
        .animation(.snappy, value: isHidden)
        .accessibilityAddTraits(isRaised ? .isSelected : [])
    }
}

private struct WalletPocket: View {
    var body: some View {
        let shape = PocketShape()
        ZStack {
            shape.fill(Color(red: 111 / 255, green: 143 / 255, blue: 151 / 255)).shadow(color: .black.opacity(0.2), radius: 1.5, y: -1)
            Image(.cloth).resizable().scaledToFill().frame(minWidth: 0, maxWidth: .infinity).frame(height: 172).clipped().padding(.top, 105).padding([.horizontal, .bottom], 8).clipShape(shape)
            shape.stroke(.linearGradient(colors: [.white.opacity(0.35), .clear], startPoint: UnitPoint(x: 0.5, y: 0.37), endPoint: UnitPoint(x: 0.5, y: 0.45)), lineWidth: 1)
            SeamShape().stroke(Color(red: 227 / 255, green: 243 / 255, blue: 246 / 255).opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 3.5]))
        }
        .frame(height: 284)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Drawn at a width of 370. The corners keep their shape at any width; only the middle stretches.
private nonisolated struct Pen {
    let rect: CGRect
    func callAsFunction(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + (x < 185 ? x : x == 185 ? rect.width / 2 : x + rect.width - 370), y: rect.minY + y) }
}

private nonisolated struct PocketShape: Shape {
    func path(in rect: CGRect) -> Path {
        let p = Pen(rect: rect)
        return Path { path in
            path.move(to: p(8, 110)); path.addQuadCurve(to: p(14, 105.3), control: p(8, 105))
            path.addQuadCurve(to: p(356, 105.3), control: p(185, 125)); path.addQuadCurve(to: p(362, 110), control: p(362, 105))
            path.addLine(to: p(362, 243)); path.addCurve(to: p(328, 277), control1: p(362, 263), control2: p(347, 277))
            path.addLine(to: p(42, 277)); path.addCurve(to: p(8, 243), control1: p(23, 277), control2: p(8, 263)); path.closeSubpath()
        }
    }
}

/// The seam runs 7 points inside the edge.
private nonisolated struct SeamShape: Shape {
    func path(in rect: CGRect) -> Path {
        let p = Pen(rect: rect)
        return Path { path in
            path.move(to: p(15, 116)); path.addQuadCurve(to: p(19, 112.5), control: p(15, 112))
            path.addQuadCurve(to: p(351, 112.5), control: p(185, 131.8)); path.addQuadCurve(to: p(355, 116), control: p(355, 112))
            path.addLine(to: p(355, 241)); path.addCurve(to: p(326, 270), control1: p(355, 258), control2: p(342, 270))
            path.addLine(to: p(44, 270)); path.addCurve(to: p(15, 241), control1: p(28, 270), control2: p(15, 258)); path.closeSubpath()
        }
    }
}

private struct WalletBalance: View {
    let balance: Cents
    let isHidden: Bool

    var body: some View {
        VStack(spacing: 8) {
            Text(isHidden ? "$ ••••" : balance.money).font(.title.bold()).line(34).contentTransition(.numericText())
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.right").font(.system(size: 11)).foregroundStyle(Color(red: 62 / 255, green: 140 / 255, blue: 165 / 255)).frame(width: 20, height: 20).background(.white, in: .circle)
                    Text("+1.8%").font(.subheadline).line(20)
                }
                .padding(.init(top: 2, leading: 4, bottom: 2, trailing: 8))
                .background(Color(red: 93 / 255, green: 181 / 255, blue: 204 / 255).opacity(0.75), in: .capsule)
                Text("(\(isHidden ? "+$ ••" : "+$ 43.92")) last month")
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity)
        .animation(.snappy, value: balance)
        .animation(.snappy, value: isHidden)
        .allowsHitTesting(false)
    }
}

private struct RoundButton: View {
    let title: LocalizedStringKey
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13)).frame(width: 28, height: 28).background(.white.opacity(0.2), in: .circle).contentShape(Circle().inset(by: -8))
        }
        .buttonStyle(.press)
        .accessibilityLabel(title)
    }
}

private struct WalletActions: View {
    let open: (Payment) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button { open(.income) } label: { ActionLabel(title: "Income", symbol: "arrow.down.left") }
            Button {} label: { Image(systemName: "arrow.left.arrow.right").font(.system(size: 15)).frame(width: 44, height: 44).pocketButton() }.accessibilityLabel("Transfer")
            Button { open(.expense) } label: { ActionLabel(title: "Expense", symbol: "arrow.up.right") }
        }
        .buttonStyle(.press)
    }
}

private struct ActionLabel: View {
    let title: LocalizedStringKey
    let symbol: String

    var body: some View {
        HStack(spacing: 8) { Image(systemName: symbol).font(.system(size: 15)); Text(title).font(.subheadline) }.frame(maxWidth: .infinity).frame(height: 44).pocketButton()
    }
}

private extension View {
    /// Pressed into the cloth: a light rim above, a blue one below.
    func pocketButton() -> some View {
        background(.white.opacity(0.08), in: .capsule)
            .overlay { Capsule().strokeBorder(.linearGradient(colors: [.white.opacity(0.6), .white.opacity(0.2), Color(red: 143 / 255, green: 227 / 255, blue: 245 / 255).opacity(0.65)], startPoint: .top, endPoint: .bottom), lineWidth: 1.2).blur(radius: 0.4) }
            .contentShape(.capsule)
    }
}
