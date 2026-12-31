import SwiftUI

enum Payment: String, CaseIterable, Identifiable { case income = "Income", expense = "Expense"; var id: Self { self } }
enum Entry: Hashable, Identifiable { case payment(Payment), goal, debt; var id: Self { self } }

struct EntrySheet: View {
    let entry: Entry

    var body: some View {
        switch entry {
        case .payment(let kind): PaymentForm(kind: kind)
        case .goal: PotForm(title: "New Goal", isDebt: false)
        case .debt: PotForm(title: "New Debt", isDebt: true)
        }
    }
}

private struct PaymentForm: View {
    @Environment(Book.self) private var book
    @State var kind: Payment
    @State private var amount = ""
    @State private var account = "Personal"

    var body: some View {
        let cents = Cents(typed: amount)
        NavigationStack {
            Form {
                Picker("Kind", selection: $kind) { ForEach(Payment.allCases) { Text(LocalizedStringKey($0.rawValue)) } }.pickerStyle(.segmented).labelsHidden().listRowBackground(Color.clear).listRowInsets(.init())
                Section {
                    TextField("Amount", text: $amount).keyboardType(.decimalPad)
                    Picker("Account", selection: $account) { ForEach(book.accounts) { Text($0.name) } }
                }
            }
            .navigationTitle("New Payment")
            .entryBar(isReady: cents != nil) { if let cents { book.pay(kind, cents, account: account) } }
        }
    }
}

private struct PotForm: View {
    @Environment(Book.self) private var book
    let title: LocalizedStringKey
    let isDebt: Bool
    @State private var name = ""
    @State private var total = ""

    var body: some View {
        let cents = Cents(typed: total), clean = name.trimmingCharacters(in: .whitespaces)
        let isTaken = (isDebt ? book.debts : book.goals).contains { $0.name == clean }
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Amount", text: $total).keyboardType(.decimalPad)
            }
            .navigationTitle(title)
            .entryBar(isReady: cents != nil && !clean.isEmpty && !isTaken) {
                guard let cents else { return }
                if isDebt { book.addDebt(clean, total: cents) } else { book.addGoal(clean, total: cents) }
            }
        }
    }
}

private struct EntryBar: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let isReady: Bool
    let done: () -> Void

    func body(content: Content) -> some View {
        content.toolbarTitleDisplayMode(.inline).toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel", systemImage: "xmark", role: .cancel) { dismiss() } }
            ToolbarItem(placement: .confirmationAction) { Button("Add", systemImage: "checkmark", role: .confirm) { done(); dismiss() }.disabled(!isReady) }
        }
    }
}
private extension View { func entryBar(isReady: Bool, done: @escaping () -> Void) -> some View { modifier(EntryBar(isReady: isReady, done: done)) } }
