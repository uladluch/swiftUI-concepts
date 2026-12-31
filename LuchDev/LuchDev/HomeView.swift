import SwiftUI

struct HomeView: View {
    @Environment(Book.self) private var book
    @Binding var entry: Entry?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    WalletView(accounts: book.accounts, balance: book.balance) { entry = .payment($0) }
                    SaveAndSpend(saved: book.saved, spent: book.spent)
                    PotsView(title: "Goals", pots: book.goals) { entry = .goal }
                    PotsView(title: "Debts", pots: book.debts) { entry = .debt }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Search", systemImage: "magnifyingglass") {} }
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                ToolbarItem(placement: .topBarTrailing) { Button("Notifications", systemImage: "bell") {} }
            }
            .navigationTitle("Home")
            .toolbarTitleDisplayMode(.inlineLarge)
        }
    }
}

private struct SaveAndSpend: View {
    let saved: [Share], spent: [Share]

    var body: some View {
        CardGroup {
            Text("Save & Spend").font(.headline)
        } cards: {
            HStack(spacing: 4) {
                Metric(title: Text("Savings"), shares: saved, note: "saved out of", limit: 800_00)
                Metric(title: Text("Expenses in \(Text("September").foregroundStyle(.primary))"), shares: spent, note: "spent out of", limit: 1_000_00)
            }
        }
    }
}

private struct Metric: View {
    let title: Text
    let shares: [Share]
    let note: LocalizedStringKey
    let limit: Cents

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            title.font(.footnote).foregroundStyle(.secondary).line(18)
            VStack(alignment: .leading, spacing: 4) {
                AmountText(shares.reduce(0) { $0 + $1.amount }).font(.title3).line(25)
                Text("\(Text(note)) \(Text(limit.parts.whole).fontWeight(.semibold).foregroundStyle(.primary))").font(.footnote).foregroundStyle(.secondary).line(18)
            }
            .padding(.top, 16)
            Track(shares: shares, limit: limit)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)                                    // one line on the narrowest iPhone too
        .card()
    }
}

private struct PotsView: View {
    let title: LocalizedStringKey
    let pots: [Pot]
    let add: () -> Void

    var body: some View {
        CardGroup {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(title).font(.headline)
                Text("(\(pots.count))").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: add) {
                HStack(spacing: 4) { Image(systemName: "plus").font(.system(size: 13)); Text("Add").font(.subheadline) }
                    .padding(.horizontal, 12).frame(minHeight: 28).background(Color(.tertiarySystemBackground), in: .capsule).contentShape(Rectangle().inset(by: -8))
            }
            .buttonStyle(.press)
        } cards: {
            VStack(spacing: 4) { ForEach(pots) { PotCard(pot: $0) } }
        }
    }
}

private struct PotCard: View {
    let pot: Pot

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(pot.name)
                Spacer()
                Group { if let date = pot.date { Text(date, format: .dateTime.day().month(.wide).year()) } else { Text("No date") } }.foregroundStyle(.secondary)
            }
            .font(.subheadline)
            .line(20)
            Text("\(AmountText.text(pot.paid))\(Text(" out of ").foregroundStyle(.secondary))\(AmountText.text(pot.total))").font(.title3).line(25)
            Track(shares: [Share(color: pot.color, amount: pot.paid)], limit: pot.total)
        }
        .card()
    }
}

// MARK: - Parts

/// A gray group with a header and white cards in it.
private struct CardGroup<Header: View, Cards: View>: View {
    @ViewBuilder let header: Header
    @ViewBuilder let cards: Cards

    var body: some View {
        VStack(spacing: 0) {
            HStack { header }.padding(.leading, 12).padding(.trailing, 8).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            cards
        }
        .padding([.horizontal, .bottom], 4)
        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 20))
    }
}

private extension View {
    func card() -> some View { padding(.horizontal, 12).padding(.vertical, 16).frame(maxWidth: .infinity, alignment: .leading).background(Color(.tertiarySystemBackground), in: .rect(cornerRadius: 16)) }
}

struct AmountText: View {
    let amount: Cents
    init(_ amount: Cents) { self.amount = amount }
    var body: some View { Self.text(amount) }

    static func text(_ amount: Cents) -> Text { Text("\(Text("\(amount.parts.whole).").fontWeight(.semibold))\(Text(amount.parts.cents).foregroundStyle(.secondary))") }
}

private struct Track: View {
    let shares: [Share]
    let limit: Cents

    var body: some View {
        GeometryReader { space in
            HStack(spacing: 1) { ForEach(shares) { $0.color.frame(width: space.size.width * CGFloat($0.amount) / CGFloat(max(limit, 1))) } }
        }
        .frame(height: 8)
        .background(.fill.tertiary)
        .clipShape(.capsule)
        .animation(.smooth, value: shares)
        .accessibilityHidden(true)
    }
}

extension View {
    /// The line height of the text style in the design. SwiftUI gives one line of text only the height of its letters.
    func line(_ height: CGFloat) -> some View { frame(minHeight: height) }
}

/// Shrinks a little under the finger.
struct PressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.scaleEffect(configuration.isPressed ? 0.95 : 1).animation(.snappy, value: configuration.isPressed) }
}
extension ButtonStyle where Self == PressButtonStyle { static var press: PressButtonStyle { PressButtonStyle() } }
