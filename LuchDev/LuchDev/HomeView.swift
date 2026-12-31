import SwiftUI

struct HomeView: View {
    @Environment(Book.self) private var book
    @Binding var isHidden: Bool
    @Binding var draft: Draft?
    @Binding var opened: Account.ID?
    @State private var position = ScrollPosition(edge: .top)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    WalletView(isHidden: $isHidden, opened: $opened) { draft = .payment($0, from: "Personal") }.zIndex(1)
                    if let opened { CardDetails(entries: book.entries.filter { $0.account == opened }) { draft = .payment($0, from: opened) }.id(opened) } else { overview }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .scrollPosition($position)
            .onChange(of: opened) { if opened != nil { withAnimation { position.scrollTo(edge: .top) } } }
            .toolbar {
                if opened != nil { ToolbarItem(placement: .topBarLeading) { Button("Put the card back", systemImage: "chevron.backward") { opened = nil } } } else {
                    ToolbarItem(placement: .topBarTrailing) { Button("Search", systemImage: "magnifyingglass") {} }
                    ToolbarSpacer(.fixed, placement: .topBarTrailing)
                    ToolbarItem(placement: .topBarTrailing) { Button("Notifications", systemImage: "bell") {} }
                }
            }
            .navigationTitle(opened ?? "Home")
            .toolbarTitleDisplayMode(opened == nil ? .inlineLarge : .inline)
        }
    }

    private var overview: some View {
        VStack(spacing: 24) {
            CardGroup("Save & Spend") {
                Pair {
                    Metric(title: Text("Savings"), shares: book.saved, note: "saved out of", limit: 800_00)
                    Metric(title: Text("Expenses in \(Text("September").foregroundStyle(.primary))"), shares: book.spent(in: .september), note: "spent out of", limit: Book.limit)
                }
            }
            .arrives()
            PotsView(title: "Goals", pots: book.goals) { draft = .goal }.arrives(1)
            ComingUp().arrives(2)
            CardGroup("Recent", note: "All cards") { Lines(of: Array(book.entries.filter { !$0.isTransfer }.prefix(4))) { EntryRow(entry: $0) } }.arrives(3)
            PotsView(title: "Debts", pots: book.debts) { draft = .debt }.arrives(4)
        }
    }
}

/// What stands under a card that is out.
private struct CardDetails: View {
    let entries: [Entry]
    let start: (Kind) -> Void

    var body: some View {
        VStack(spacing: 24) {
            HStack(spacing: 8) {
                ForEach([Kind.income, .transfer, .expense]) { kind in
                    Button { start(kind) } label: {
                        VStack(spacing: 5) { Image(systemName: kind.symbol).font(.system(size: 17)).foregroundStyle(.tint).frame(height: 20); Text(kind.rawValue).font(.footnote.weight(.medium)) }
                            .frame(maxWidth: .infinity, minHeight: 62).background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 20)).contentShape(.rect)
                    }
                    .buttonStyle(.press)
                }
            }
            .arrives()
            CardGroup("September", count: entries.count) { Lines(of: entries) { EntryRow(entry: $0) } }.arrives(1)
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
                AmountText(shares.total).font(.title3).line(25)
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

/// Goals or debts: what each is, how far it has come, and what a month asks for.
private struct PotsView: View {
    @Environment(\.isHidden) private var isHidden
    let title: LocalizedStringKey
    let pots: [Pot]
    let add: () -> Void

    var body: some View {
        CardGroup {
            GroupTitle(title: title, count: pots.count)
            Button(action: add) {
                HStack(spacing: 4) { Image(systemName: "plus").font(.system(size: 13)); Text("Add").font(.subheadline) }
                    .padding(.horizontal, 12).frame(minHeight: 28).background(Color(.tertiarySystemBackground), in: .capsule).contentShape(Rectangle().inset(by: -8))
            }
            .buttonStyle(.press)
        } cards: {
            VStack(spacing: 4) { ForEach(pots) { card($0) } }
        }
    }
    private func card(_ pot: Pot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Tile(symbol: pot.symbol, color: pot.color)
                VStack(alignment: .leading, spacing: 2) { Text(pot.name).font(.subheadline); Text(pot.date, format: .dateTime.day().month(.wide).year()).font(.footnote).foregroundStyle(.secondary) }
                Spacer()
                Text(Double(pot.paid) / Double(max(1, pot.total)), format: .percent.precision(.fractionLength(0))).font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
            }
            .padding(.bottom, 4)
            Text("\(AmountText.text(pot.paid, isHidden: isHidden))\(Text(" out of ").foregroundStyle(.secondary))\(AmountText.text(pot.total, isHidden: isHidden))").font(.title3).line(25)
            Track(shares: [Share(id: pot.id, color: pot.color, amount: pot.paid)], limit: pot.total)
            HStack(spacing: 4) { Money(pot.monthly); Text("a month will do it") }.font(.footnote).foregroundStyle(.secondary)
        }
        .card()
    }
}

/// Leaves of a tear-off calendar.
private struct ComingUp: View {
    private struct Bill: Identifiable { let name: String, amount: Cents, day: Int; var id: String { name } }
    @Environment(\.isHidden) private var isHidden
    private let bills = [Bill(name: "Phone Plan", amount: 19_50, day: 1), Bill(name: "Internet", amount: 23_00, day: 2)]

    var body: some View {
        CardGroup("Coming Up", note: isHidden ? "$ ••••" : bills.reduce(0) { $0 + $1.amount }.money) {
            Pair {
                ForEach(bills) { bill in
                    HStack(spacing: 10) {
                        VStack(spacing: 0) {
                            Text("OCT").font(.system(size: 9, weight: .semibold)).foregroundStyle(.white).frame(maxWidth: .infinity).frame(height: 14).background(.red)
                            Text("\(bill.day)").font(.system(size: 21, weight: .medium)).foregroundStyle(.black).frame(maxHeight: .infinity)
                        }
                        .frame(width: 40, height: 44).background(.white).clipShape(.rect(cornerRadius: 9)).shadow(color: .black.opacity(0.16), radius: 1.5, y: 1)
                        VStack(alignment: .leading, spacing: 2) { Text(bill.name).font(.subheadline); Money(bill.amount).font(.footnote).foregroundStyle(.secondary) }.lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .card(12)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
