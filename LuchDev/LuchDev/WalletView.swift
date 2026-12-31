import SwiftUI

/// The back of the wallet, three cards of full size, the pocket over them. A tap takes a card out; another one turns it over.
struct WalletView: View {
    @Environment(Book.self) private var book
    @Environment(\.dye) private var dye
    @Environment(\.accessibilityReduceMotion) private var isStill
    @Binding var isHidden: Bool
    @Binding var opened: Account.ID?
    let start: (Kind) -> Void
    @State private var turned: Account.ID?
    /// The cards come out of the pocket once, when the screen appears.
    @State private var isOut = false

    var body: some View {
        let isOpen = opened != nil
        ZStack(alignment: .top) {
            Image(dye.back).resizable().frame(height: 236).shadow(color: .black.opacity(0.2), radius: 14, y: 10).padding(.top, 64).away(isOpen).accessibilityHidden(true)
            ZStack(alignment: .top) { ForEach(book.accounts.enumerated(), id: \.element.id) { i, account in card(account, at: i) } }
                .mask { Rectangle().padding(.horizontal, -60).padding(.top, -120).padding(.bottom, isOpen ? -200 : 12) }      // never below the pocket
            pocket.accessibilityElement(children: .contain).padding(.top, 114).away(isOpen).allowsHitTesting(!isOpen).accessibilityHidden(isOpen)
        }
        .frame(height: isOpen ? 232 : 300, alignment: .top)
        .foregroundStyle(.white)
        .objectType()
        .animation(.smooth(duration: 0.55), value: opened)
        .onAppear { isOut = true }
        .onChange(of: opened) { turned = nil }                       // a card comes out with its face up
        .sensoryFeedback(.impact(weight: .light), trigger: opened)
        .sensoryFeedback(.impact(weight: .medium), trigger: turned)
    }

    private func card(_ account: Account, at i: Int) -> some View {
        let isTaken = opened == account.id, down = CGFloat(134 - i * 37)
        return Button {
            if isTaken { withAnimation(isStill ? nil : .smooth(duration: 0.5)) { turned = turned == nil ? account.id : nil } } else { opened = account.id }
        } label: { CardView(account: account, isTaken: isTaken, isTurned: turned == account.id) }
            .buttonStyle(.lift)
            .jumps(when: account.amount)
            .padding(.horizontal, isTaken ? 0 : 15)
            .frame(height: isTaken ? 232 : 214)
            .offset(y: isTaken ? 0 : CGFloat(i) * 37 + (isOut || isStill ? 0 : down))
            .animation(.spring(duration: 0.7, bounce: 0.15).delay(0.12 + Double(2 - i) * 0.07), value: isOut)
            .away(opened != nil && !isTaken)
            .accessibilityHidden(opened != nil && !isTaken)
            .accessibilityLabel(Text("\(account.name) card, \(isHidden ? "amount hidden" : account.amount.money)"))
            .accessibilityHint(isTaken ? (turned == nil ? "Shows the back" : "Shows the front") : "Takes the card out")
    }

    private var pocket: some View {
        let before = max(1, book.balance - book.change), share = (Double(abs(book.change)) / Double(before)).formatted(.percent.precision(.fractionLength(1)).locale(Locale(identifier: "en_US")))
        return ZStack(alignment: .top) {
            VStack(spacing: 2) {
                Money(book.balance).font(.title.bold()).line(34)
                HStack(spacing: 4) {
                    if !isHidden { Image(systemName: book.change < 0 ? "arrow.down.left" : "arrow.up.right").font(.system(size: 11)) }
                    Text(isHidden ? "The balance is hidden" : "\(book.change.signed) · \(share) this month").font(.subheadline).monospacedDigit()
                }
                .line(20)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .shadow(color: .black.opacity(0.5), radius: 0.5, y: 1)
            .padding(.horizontal, 56)
            .padding(.top, 32)
            HStack {
                Mark(size: 30).foil()
                Spacer()
                Button { withAnimation(.snappy) { isHidden.toggle() } } label: { Image(systemName: isHidden ? "eye.fill" : "eye.slash.fill").font(.system(size: 13)).frame(width: 28, height: 28).pressed(in: .circle).contentShape(Circle().inset(by: -8)) }
                    .buttonStyle(.press)
                    .accessibilityLabel(isHidden ? "Show the balance" : "Hide the balance")
            }
            .padding(.horizontal, 24)
            .padding(.top, 34)
            HStack(spacing: 8) {
                action(.income)
                Button { start(.transfer) } label: { Image(systemName: Kind.transfer.symbol).font(.system(size: 15)).frame(width: 44, height: 44).pressed(in: .circle) }.accessibilityLabel("Transfer")
                action(.expense)
            }
            .buttonStyle(.press)
            .padding(.horizontal, 20)
            .padding(.top, 118)
        }
        .frame(height: 186, alignment: .top)
        .background { Image(dye.pocket).resizable().shadow(color: .black.opacity(0.34), radius: 3, y: -2).accessibilityHidden(true) }
    }
    private func action(_ kind: Kind) -> some View {
        Button { start(kind) } label: {
            HStack(spacing: 8) { Image(systemName: kind.symbol).font(.system(size: 15)); Text(kind.rawValue).font(.subheadline.weight(.medium)) }.shadow(color: .black.opacity(0.5), radius: 0.5, y: 1).frame(maxWidth: .infinity).frame(height: 44).pressed(in: .capsule)
        }
    }
}

private extension View {
    /// Down and out of the way while a card is out.
    func away(_ isAway: Bool) -> some View { modifier(Away(isAway: isAway)) }
    /// Money came or went: the card jumps.
    func jumps(when amount: Cents) -> some View { modifier(Jump(amount: amount)) }
}
private struct Away: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var isStill
    let isAway: Bool
    func body(content: Content) -> some View { content.offset(y: isAway && !isStill ? 330 : 0).opacity(isAway ? 0 : 1) }
}
private struct Jump: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var isStill
    let amount: Cents
    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: 0.0, trigger: amount) { [isStill] view, y in view.offset(y: isStill ? 0 : y) } keyframes: { _ in
            LinearKeyframe(0, duration: 0.4); CubicKeyframe(-16, duration: 0.22); SpringKeyframe(0, duration: 0.5, spring: .bouncy)
        }
    }
}
private struct LiftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.offset(y: configuration.isPressed ? -5 : 0).animation(.snappy, value: configuration.isPressed) }
}
private extension ButtonStyle where Self == LiftButtonStyle { static var lift: LiftButtonStyle { LiftButtonStyle() } }

/// Both sides of a bank card. In the hand it leans after the finger.
private struct CardView: View {
    @Environment(\.accessibilityReduceMotion) private var isStill
    let account: Account
    let isTaken: Bool
    let isTurned: Bool
    /// Goes back by itself, also when the page takes the finger over to scroll.
    @GestureState(resetTransaction: Transaction(animation: .bouncy)) private var lean = CGPoint.zero

    var body: some View {
        Sides(angle: isTurned ? 180 : 0) { front } back: { back }
            .rotation3DEffect(.degrees(-lean.y * 14), axis: (x: 1, y: 0, z: 0), perspective: 0.4)
            .rotation3DEffect(.degrees(lean.x * 18), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
            .shadow(color: .black.opacity(isTaken ? 0.22 : 0.3), radius: isTaken ? 14 : 2, y: isTaken ? 14 : -1)
            .simultaneousGesture(DragGesture(minimumDistance: 8).updating($lean) { drag, lean, transaction in
                transaction.animation = .interactiveSpring
                lean = CGPoint(x: min(0.5, max(-0.5, drag.translation.width / 260)), y: min(0.5, max(-0.5, drag.translation.height / 180)))
            }, isEnabled: isTaken && !isStill)
    }

    private func satin(_ content: some View) -> some View {
        let shape = RoundedRectangle(cornerRadius: 15, style: .continuous)
        return content.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background { Image(account.satin).resizable() }
            .overlay { if isTaken { LinearGradient(stops: [.init(color: .clear, location: 0.38), .init(color: .white.opacity(0.26), location: 0.5), .init(color: .clear, location: 0.62)], startPoint: UnitPoint(x: lean.x * 2.4 - 0.9, y: 0), endPoint: UnitPoint(x: lean.x * 2.4 + 0.3, y: 1)).allowsHitTesting(false) } }
            .clipShape(shape)
            .overlay { shape.strokeBorder(.linearGradient(colors: [.white.opacity(0.4), .clear, .black.opacity(0.12)], startPoint: .top, endPoint: .bottom), lineWidth: 0.7) }
            .contentShape(shape)
    }
    private var front: some View {
        satin(VStack(alignment: .leading, spacing: 0) {
            HStack { Text(account.name).fontWeight(.medium); Spacer(); Money(account.amount).fontWeight(.semibold) }.font(.subheadline).line(20)
            HStack(spacing: 10) { Chip(); Image(systemName: "wave.3.right").font(.system(size: 17, weight: .medium)) }.padding(.top, 30)
            Spacer()
            HStack(alignment: .bottom) { VStack(alignment: .leading, spacing: 2) { Text("•••• \(account.last)").font(.system(.body, design: .monospaced, weight: .medium)); Text("Ulad Luch").font(.footnote) }; Spacer(); Mark(size: 40) }
        }
        .shadow(color: .black.opacity(0.28), radius: 0.8, y: 0.5).padding(.init(top: 8, leading: 16, bottom: 14, trailing: 16)))
    }
    private var back: some View {
        satin(VStack(alignment: .leading, spacing: 0) {
            Color(white: 0.12).frame(height: 38).padding(.top, 20).padding(.horizontal, -16)
            Text("0000 1996 0827 \(account.last)").font(.system(.body, design: .monospaced, weight: .medium)).padding(.top, 14)
            Spacer()
            HStack(alignment: .bottom, spacing: 28) { detail("Valid until", account.until); detail("Code", "•••"); Spacer(); Mark(size: 40) }
        }
        .shadow(color: .black.opacity(0.28), radius: 0.8, y: 0.5).padding(.init(top: 0, leading: 16, bottom: 14, trailing: 16)))
    }
    private func detail(_ title: LocalizedStringKey, _ value: String) -> some View { VStack(alignment: .leading, spacing: 2) { Text(title).font(.caption); Text(value).font(.subheadline.weight(.medium)) } }
}

/// Turns around its middle, and shows the side that faces us.
@Animatable
private struct Sides<Front: View, Back: View>: View {
    var angle: Double
    @AnimatableIgnored let front: Front
    @AnimatableIgnored let back: Back
    init(angle: Double, @ViewBuilder front: () -> Front, @ViewBuilder back: () -> Back) { self.angle = angle; self.front = front(); self.back = back() }

    var body: some View {
        ZStack { if angle < 90 { front } else { back.rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0)) } }.rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
    }
}

private struct Chip: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(.linearGradient(colors: [Color(red: 0.95, green: 0.89, blue: 0.75), Color(red: 0.80, green: 0.68, blue: 0.45), Color(red: 0.92, green: 0.84, blue: 0.65), Color(red: 0.72, green: 0.58, blue: 0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                Path { p in for (a, b) in [((0, 10), (13, 10)), ((0, 20), (13, 20)), ((27, 10), (40, 10)), ((27, 20), (40, 20)), ((13, 0), (13, 30)), ((27, 0), (27, 30)), ((13, 15), (27, 15))] { p.move(to: CGPoint(x: a.0, y: a.1)); p.addLine(to: CGPoint(x: b.0, y: b.1)) } }
                    .stroke(Color(red: 0.48, green: 0.36, blue: 0.17).opacity(0.55), lineWidth: 1)
            }
            .frame(width: 40, height: 30)
    }
}
