import SwiftUI

struct PaymentSheet: View {
    @Environment(Book.self) private var book
    @Environment(\.isHidden) private var isHidden
    @State var kind: Kind
    @State var account: Account.ID
    let done: (Payment) -> Void
    @State private var typed = ""
    @State private var name = ""
    @State private var to: Account.ID?
    @State private var category = Sign.categories[0]
    @State private var source = Sign.sources[0]
    @State private var date = Date.today
    @FocusState private var isNaming: Bool

    var body: some View {
        let amount = Cents(typed: typed), has = book.accounts.first { $0.id == account }?.amount ?? 0, isWrong = kind != .income && amount > has
        // In a transfer the first other card gets the money, until another one is chosen.
        let target = to.flatMap { $0 == account ? nil : $0 } ?? book.accounts.first { $0.id != account }?.id ?? account
        MakingSheet(title: "New Payment", isReady: amount > 0 && !isWrong) {
            done(Payment(kind: kind, amount: amount, name: name.trimmingCharacters(in: .whitespaces), account: account, to: target, about: kind == .income ? source : category, date: date))
        } content: {
            Picker("Kind", selection: $kind) { ForEach([Kind.income, .expense, .transfer]) { Text($0.rawValue) } }.pickerStyle(.segmented)
            Counting(typed: typed, isWrong: isWrong, isActive: !isNaming, note: note(amount, has: has, isWrong: isWrong))
            Rack(from: account, to: kind == .transfer ? target : nil, note: kind == .transfer ? "\(account) → \(target)" : kind == .income ? "Comes to \(account)" : "Paid with \(account)") { take($0, target: target) }
            switch kind {
            case .expense: Signs(of: Sign.categories, chosen: $category).transition(.opacity)
            case .income: Signs(of: Sign.sources, chosen: $source).transition(.opacity)
            case .transfer: EmptyView()
            }
            NoteField {
                if kind == .transfer { Text("Arrives at once").foregroundStyle(.secondary) } else { TextField(kind == .income ? "From whom" : "Where", text: $name).focused($isNaming).submitLabel(.done) }
            } date: { DatePicker("Date", selection: $date, in: .on(2026, 9, 1)...Date.today, displayedComponents: .date) }
            Keypad(typed: $typed) { isNaming = false }
        }
        .animation(.smooth, value: kind)
    }

    private func note(_ amount: Cents, has: Cents, isWrong: Bool) -> String {
        func money(_ cents: Cents) -> String { isHidden ? "$ ••••" : cents.money }
        return isWrong ? "Only \(money(has)) on \(account)" : amount > 0 ? "\(money(has + (kind == .income ? amount : -amount))) will be on \(account)" : "\(money(has)) on \(account)"
    }
    /// In a transfer the third card becomes the one that gets, and a tap on either of the two turns the money around.
    private func take(_ card: Account.ID, target: Account.ID) {
        if kind != .transfer { account = card } else if card == account || card == target { to = account; account = target } else { to = card }
    }
}

/// A new goal or a new debt.
struct PotSheet: View {
    @Environment(\.isHidden) private var isHidden
    let title: LocalizedStringKey
    var isDebt = false
    let taken: [String]
    let add: (Pot) -> Void
    @State private var typed = ""
    @State private var name = ""
    @State private var reason: Sign?
    @State private var date = Date.on(2027, 6, 1)
    @FocusState private var isNaming: Bool

    var body: some View {
        let amount = Cents(typed: typed), clean = name.trimmingCharacters(in: .whitespaces), about = reason ?? (isDebt ? Sign.reasons[5] : Sign.reasons[0])
        let isTaken = taken.contains(clean)
        MakingSheet(title: title, isReady: amount > 0 && !clean.isEmpty && !isTaken) {
            add(Pot(name: clean, symbol: about.symbol, color: about.color, date: date, paid: 0, total: amount))
        } content: {
            Counting(typed: typed, isWrong: false, isActive: !isNaming, note: isTaken ? "You already have “\(clean)”" : amount > 0 ? "\(isHidden ? "$ ••••" : (amount / Pot.months(until: date)).money) a month until then" : isDebt ? "How much to give back" : "How much to save")
            Signs(of: Sign.reasons, chosen: Binding { about } set: { reason = $0 })
            NoteField { TextField("Name", text: $name).focused($isNaming).submitLabel(.done) } date: { DatePicker("Date", selection: $date, in: Date.on(2026, 9, 21)..., displayedComponents: .date) }
            Keypad(typed: $typed, digits: 7) { isNaming = false }
        }
    }
}

// MARK: - Parts

/// Cancel and Add in the bar, the keys at the bottom, the number in the middle of what is left.
private struct MakingSheet<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: LocalizedStringKey
    let isReady: Bool
    let done: () -> Void
    @ViewBuilder let content: Content
    @State private var isSent = false

    var body: some View {
        NavigationStack {
            GeometryReader { space in
                ScrollView { VStack(spacing: 14) { content }.padding(.horizontal, 16).padding(.vertical, 4).frame(minHeight: space.size.height) }.scrollBounceBehavior(.basedOnSize).scrollDismissesKeyboard(.interactively)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(title)
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark", role: .cancel) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "checkmark", role: .confirm) { guard !isSent else { return }; isSent = true; done(); dismiss() }.disabled(!isReady)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }
}

/// The number in the making.
private struct Counting: View {
    @Environment(\.accessibilityReduceMotion) private var isStill
    let typed: String
    let isWrong: Bool
    let isActive: Bool
    let note: String

    var body: some View {
        let halves = typed.split(separator: ".", omittingEmptySubsequences: false), whole = String((Int(halves.first ?? "") ?? 0).formatted(.number.locale(Locale(identifier: "en_US"))).replacing(",", with: " "))
        VStack(spacing: 2) {
            HStack(spacing: 6) {
                Text("$").font(.system(size: 35, weight: .medium)).foregroundStyle(isWrong ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                HStack(spacing: 4) {
                    Text(halves.count > 1 ? "\(whole).\(halves[1])" : whole).font(.system(size: 64, weight: .semibold)).monospacedDigit().contentTransition(.numericText()).foregroundStyle(isWrong ? AnyShapeStyle(.red) : typed.isEmpty ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.primary))
                    if isActive { Capsule().fill(.tint).frame(width: 3, height: 51).phaseAnimator(isStill ? [1.0] : [1.0, 0.0]) { $0.opacity($1) } animation: { _ in .linear(duration: 0.1).delay(0.5) } }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(height: 70)
            .keyframeAnimator(initialValue: 0.0, trigger: isWrong) { [isWrong, isStill] view, x in view.offset(x: isWrong && !isStill ? x : 0) } keyframes: { _ in CubicKeyframe(-9, duration: 0.08); CubicKeyframe(7, duration: 0.1); CubicKeyframe(-4, duration: 0.1); CubicKeyframe(0, duration: 0.12) }
            Text(note).font(.subheadline).foregroundStyle(isWrong ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary)).monospacedDigit().line(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.snappy(duration: 0.25), value: typed)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sensoryFeedback(.error, trigger: isWrong) { $1 }
        .accessibilityElement(children: .combine)
    }
}

/// The cards stand behind a strap of leather. The one that pays is pulled out; the one that gets is half way.
private struct Rack: View {
    @Environment(Book.self) private var book
    @Environment(\.dye) private var dye
    @Environment(\.isHidden) private var isHidden
    let from: Account.ID
    let to: Account.ID?
    let note: String
    let take: (Account.ID) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 8) {
                ForEach(book.accounts) { account in
                    let isFrom = account.id == from, isTo = account.id == to
                    Button { take(account.id) } label: {
                        VStack(alignment: .leading, spacing: 1) { Text(account.name).font(.caption.weight(.semibold)); Money(account.amount).font(.caption2) }
                            .lineLimit(1).minimumScaleFactor(0.8).shadow(color: .black.opacity(0.28), radius: 0.8, y: 0.5)
                            .padding(.horizontal, 10).padding(.top, 7).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .background { Image(account.satin).resizable().scaledToFill() }.clipShape(.rect(cornerRadius: 11)).contentShape(.rect)
                    }
                    .buttonStyle(.press)
                    .saturation(isFrom || isTo ? 1 : 0.75).brightness(isFrom || isTo ? 0 : -0.06)
                    .shadow(color: .black.opacity(0.2), radius: 2, y: -1)
                    .frame(height: 74)
                    .offset(y: isFrom ? -24 : isTo ? -11 : 0)
                    .accessibilityAddTraits(isFrom || isTo ? .isSelected : [])
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 22)
            Text(note).font(.subheadline.weight(.medium)).shadow(color: .black.opacity(0.4), radius: 0.5, y: 1).contentTransition(.opacity).frame(maxWidth: .infinity).frame(height: 58)
                .background { Image(dye.strap).resizable().shadow(color: .black.opacity(0.22), radius: 4, y: 2).accessibilityHidden(true) }
        }
        .foregroundStyle(.white)
        .frame(height: 122, alignment: .bottom)
        .objectType()
        .animation(.bouncy, value: from)
        .animation(.bouncy, value: to)
        .sensoryFeedback(.selection, trigger: from + (to ?? ""))
    }
}

private struct NoteField<Field: View, Day: View>: View {
    @ViewBuilder let field: Field
    @ViewBuilder let date: Day
    var body: some View { HStack(spacing: 8) { field.frame(maxWidth: .infinity, alignment: .leading); date.labelsHidden() }.padding(.leading, 16).padding(.trailing, 8).frame(minHeight: 52).background(Color(.secondarySystemGroupedBackground), in: .capsule) }
}

private struct Keypad: View {
    @Binding var typed: String
    /// Of dollars. A house costs more than a coffee.
    var digits = 5
    let touch: () -> Void

    var body: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 2) { ForEach(["123", "456", "789", ".0<"], id: \.self) { row in GridRow { ForEach(Array(row), id: \.self) { key($0) } } } }.dynamicTypeSize(...DynamicTypeSize.xxLarge).sensoryFeedback(.impact(weight: .light), trigger: typed)
    }
    private func key(_ key: Character) -> some View {
        Button { touch(); typed = press(key) } label: {
            Group { if key == "<" { Image(systemName: "delete.left").font(.system(size: 24)) } else { Text(String(key)).font(.system(size: 27)) } }.frame(maxWidth: .infinity).frame(height: 52).contentShape(.rect)
        }
        .buttonStyle(KeyStyle())
        .buttonRepeatBehavior(key == "<" ? .enabled : .disabled)
        .accessibilityLabel(key == "<" ? "Delete" : key == "." ? "Point" : String(key))
    }
    private func press(_ key: Character) -> String {
        if key == "<" { return String(typed.dropLast()) }
        if key == "." { return typed.contains(".") ? typed : (typed.isEmpty ? "0." : typed + ".") }
        let next = typed == "0" ? String(key) : typed + String(key), halves = next.split(separator: ".", omittingEmptySubsequences: false)
        return halves[0].count > digits || (halves.count > 1 && halves[1].count > 2) ? typed : next
    }
}
private struct KeyStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.background(.fill.tertiary.opacity(configuration.isPressed ? 1 : 0), in: .rect(cornerRadius: 14)).scaleEffect(configuration.isPressed ? 0.95 : 1).animation(.snappy(duration: 0.2), value: configuration.isPressed) }
}
