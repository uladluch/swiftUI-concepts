import SwiftUI

/// Money is counted in cents.
typealias Cents = Int

extension Cents {
    /// "$ 2 440" and "88": the cents are drawn lighter than the rest.
    var parts: (whole: String, cents: String) {
        let whole = (magnitude / 100).formatted(.number.locale(Locale(identifier: "en_US"))).replacing(",", with: " ")
        let cents = magnitude % 100
        return ("\(self < 0 ? "−" : "")$ \(whole)", cents < 10 ? "0\(cents)" : "\(cents)")
    }
    var money: String { "\(parts.whole).\(parts.cents)" }

    /// What a person typed, with a point or a comma.
    init?(typed: String) {
        guard let value = Decimal(string: typed.replacing(",", with: "."), locale: Locale(identifier: "en_US")), value > 0, value < 1_000_000_000 else { return nil }
        self = NSDecimalNumber(decimal: value * 100).intValue
    }
}

struct Account: Identifiable {
    let name: String
    let satin: ImageResource
    var amount: Cents
    var id: String { name }
}

struct Pot: Identifiable {
    let name: String
    let date: Date?
    let color: Color
    let paid: Cents
    let total: Cents
    var id: String { name }
}

struct Share: Identifiable, Equatable {
    let color: Color
    let amount: Cents
    var id: Color { color }
}

@Observable
final class Book {
    private(set) var accounts = [
        Account(name: "Nest Egg", satin: .satinGreen, amount: 984_52),
        Account(name: "Business development", satin: .satinBlue, amount: 858_23),
        Account(name: "Personal", satin: .satinOrange, amount: 598_13),
    ]
    private(set) var goals = [Pot(name: "Trip to Japan", date: day(2026, 9, 21), color: .red, paid: 1_250_00, total: 5_000_00)]
    private(set) var debts = [Pot(name: "Loan from Alex", date: day(2027, 3, 1), color: .indigo, paid: 300_00, total: 900_00)]
    private(set) var spent = [Share(color: .green, amount: 90_00), Share(color: .accentColor, amount: 80_00), Share(color: .purple, amount: 65_00), Share(color: .orange, amount: 50_00), Share(color: .red, amount: 42_50)]
    let saved = [Share(color: .accentColor, amount: 192_00), Share(color: .orange, amount: 168_00), Share(color: .green, amount: 60_00)]

    var balance: Cents { accounts.reduce(0) { $0 + $1.amount } }

    func pay(_ kind: Payment, _ amount: Cents, account name: Account.ID) {
        guard let i = accounts.firstIndex(where: { $0.id == name }) else { return }
        accounts[i].amount += kind == .income ? amount : -amount
        guard kind == .expense else { return }
        let other = spent.first { $0.color == .gray }?.amount ?? 0
        spent.removeAll { $0.color == .gray }
        spent.append(Share(color: .gray, amount: other + amount))
    }
    func addGoal(_ name: String, total: Cents) { goals.append(Pot(name: name, date: nil, color: .teal, paid: 0, total: total)) }
    func addDebt(_ name: String, total: Cents) { debts.append(Pot(name: name, date: nil, color: .teal, paid: 0, total: total)) }

    private static func day(_ y: Int, _ m: Int, _ d: Int) -> Date? { Calendar(identifier: .gregorian).date(from: DateComponents(year: y, month: m, day: d)) }
}
