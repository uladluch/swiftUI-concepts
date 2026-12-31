import SwiftUI

struct BudgetView: View {
    private struct Line: Identifiable { let name: LocalizedStringKey, symbol: String, amount: Cents; var id: String { symbol } }
    private let lines = [
        Line(name: "Home", symbol: "house.fill", amount: 90_00), Line(name: "Transport", symbol: "location.fill", amount: 80_00), Line(name: "Fun", symbol: "star.fill", amount: 65_00),
        Line(name: "Health", symbol: "heart.fill", amount: 50_00), Line(name: "Bills", symbol: "bolt.fill", amount: 42_50),
    ]

    var body: some View {
        NavigationStack {
            List { Section("September") { ForEach(lines) { line in LabeledContent { Text(line.amount.money) } label: { Label(line.name, systemImage: line.symbol) } } } }.navigationTitle("Budget")
        }
    }
}

struct ProfileView: View {
    var body: some View {
        NavigationStack { List { LabeledContent("Name", value: "Ulad Luch"); LabeledContent("Currency", value: "USD") }.navigationTitle("Profile") }
    }
}
