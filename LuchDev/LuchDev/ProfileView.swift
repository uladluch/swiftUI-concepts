import SwiftUI

struct ProfileView: View {
    @Environment(Book.self) private var book
    @Binding var dye: Dye
    @Binding var look: Look
    @Binding var isHidden: Bool
    @Binding var tellsPayments: Bool
    let open: (Account.ID) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    holder
                    CardGroup("Leather", note: dye.rawValue) { dyes }.arrives()
                    CardGroup("Appearance") { looks }.arrives(1)
                    CardGroup("Cards", count: book.accounts.count) { Lines(of: book.accounts, inset: 56) { card($0) } }.arrives(2)
                    CardGroup("Settings") {
                        VStack(spacing: 0) {
                            setting("Hide the amounts", symbol: "eye.slash.fill", color: .accentColor, isOn: $isHidden)
                            Divider().padding(.leading, 44)
                            setting("Tell me about each payment", symbol: "bell.fill", color: .red, isOn: $tellsPayments)
                        }
                        .card(4)
                    }
                    .arrives(3)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .navigationTitle("Profile")
            .toolbarTitleDisplayMode(.inlineLarge)
        }
        .sensoryFeedback(.selection, trigger: dye)
        .sensoryFeedback(.selection, trigger: look)
    }

    private var holder: some View {
        VStack(spacing: 16) {
            Mark(size: 72)
            VStack(spacing: 2) { Text("Ulad Luch").font(.title2.weight(.semibold)); Text("Three cards · since 2024").font(.footnote).opacity(0.85) }
        }
        .foil()
        .frame(maxWidth: .infinity)
        .frame(height: 212)
        .background { Image(dye.panel).resizable().id(dye).transition(.opacity).shadow(color: .black.opacity(0.2), radius: 14, y: 10) }
        .objectType()
        .accessibilityElement(children: .combine)
    }
    private var dyes: some View {
        HStack(spacing: 0) {
            ForEach(Dye.allCases) { item in
                Button { withAnimation(.smooth) { dye = item } } label: {
                    Image(item.panel).resizable().frame(width: 370, height: 212).frame(width: 50, height: 50).clipShape(.circle)
                        .overlay { Circle().strokeBorder(.linearGradient(colors: [.white.opacity(0.25), .black.opacity(0.3)], startPoint: .top, endPoint: .bottom), lineWidth: 1) }
                        .padding(5)
                        .overlay { Circle().strokeBorder(.tint, lineWidth: 2).opacity(item == dye ? 1 : 0) }
                        .frame(maxWidth: .infinity).contentShape(.rect)
                }
                .buttonStyle(.press)
                .accessibilityLabel(item.rawValue)
                .accessibilityAddTraits(item == dye ? .isSelected : [])
            }
        }
        .card()
    }
    private var looks: some View {
        HStack(spacing: 0) {
            ForEach(Look.allCases) { item in
                let isChosen = item == look, shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
                Button { look = item } label: {
                    VStack(spacing: 6) {
                        ZStack {
                            SmallHome(dye: dye, isDark: item == .dark)
                            if item == .automatic { SmallHome(dye: dye, isDark: true).mask(alignment: .trailing) { Rectangle().frame(width: 32) } }      // one half of each
                        }
                        .frame(width: 64, height: 118).clipShape(shape)
                        .overlay { shape.inset(by: isChosen ? -2 : -1).strokeBorder(isChosen ? AnyShapeStyle(.tint) : AnyShapeStyle(.separator), lineWidth: isChosen ? 2 : 1) }
                        Text(item.rawValue).font(.footnote)
                        Image(systemName: isChosen ? "checkmark.circle.fill" : "circle").font(.system(size: 20)).foregroundStyle(isChosen ? AnyShapeStyle(.white) : AnyShapeStyle(.tertiary), .tint).contentTransition(.symbolEffect(.replace))
                    }
                    .frame(maxWidth: .infinity).contentShape(.rect)
                }
                .buttonStyle(.press)
                .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
        }
        .animation(.snappy, value: look)
        .card()
    }
    private func card(_ account: Account) -> some View {
        Button { open(account.id) } label: {
            HStack(spacing: 12) {
                Image(account.satin).resizable().frame(width: 44, height: 28).clipShape(.rect(cornerRadius: 5)).shadow(color: .black.opacity(0.3), radius: 0.8, y: 0.5)
                VStack(alignment: .leading, spacing: 2) { Text(account.name).font(.subheadline); Text("•••• \(account.last) · until \(account.until)").font(.footnote).foregroundStyle(.secondary) }
                Spacer()
                Money(account.amount).font(.subheadline).foregroundStyle(.secondary)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(.tertiary)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.press)
    }
    private func setting(_ title: LocalizedStringKey, symbol: String, color: Color, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { HStack(spacing: 12) { Tile(symbol: symbol, color: color); Text(title).font(.subheadline) } }.frame(minHeight: 56)
    }
}

/// A small Home with the wallet in it. It keeps its colors in both looks.
private struct SmallHome: View {
    let dye: Dye
    let isDark: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Capsule().fill(isDark ? .white : Color(white: 0.11)).frame(width: 24, height: 5)
            Image(dye.pocket).resizable().frame(height: 30)
            ForEach(0..<2) { _ in RoundedRectangle(cornerRadius: 5).fill(isDark ? Color(white: 0.17) : Color(red: 0.925, green: 0.925, blue: 0.945)).frame(height: 22) }
        }
        .padding(.horizontal, 6).padding(.top, 14)
        .frame(width: 64, height: 118, alignment: .top)
        .background(isDark ? .black : .white)
    }
}
