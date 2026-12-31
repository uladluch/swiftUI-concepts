import SwiftUI

/// Money is counted in cents, so sums stay exact.
typealias Cents = Int

extension Cents {
    /// "$ 2 440" and "88": the cents are drawn lighter than the rest.
    var parts: (whole: String, cents: String) {
        let whole = (magnitude / 100).formatted(.number.locale(Locale(identifier: "en_US"))).replacing(",", with: " ")
        let cents = magnitude % 100
        return ("\(self < 0 ? "−" : "")$ \(whole)", cents < 10 ? "0\(cents)" : "\(cents)")
    }
    var money: String { "\(parts.whole).\(parts.cents)" }
    var signed: String { self > 0 ? "+\(money)" : money }

    /// What the keypad has made: "42.5" is 42 dollars and 50 cents.
    init(typed: String) {
        let halves = typed.split(separator: ".", omittingEmptySubsequences: false), cents = halves.count > 1 ? String(halves[1]) : ""
        self = (Int(halves.first ?? "") ?? 0) * 100 + (Int(cents.padding(toLength: 2, withPad: "0", startingAt: 0)) ?? 0)
    }
}

enum Kind: String, CaseIterable, Identifiable {
    case income = "Income", expense = "Expense", transfer = "Transfer"
    var id: Self { self }
    var symbol: String { switch self { case .income: "arrow.down.left"; case .expense: "arrow.up.right"; case .transfer: "arrow.left.arrow.right" } }
}

/// A round sign to choose: a category, a source of money, what a goal is about.
struct Sign: Identifiable, Hashable {
    let name: String, symbol: String, color: Color
    var limit: Cents = 0
    var id: String { name }

    static let categories = [
        Sign(name: "Home", symbol: "house.fill", color: .green, limit: 250_00), Sign(name: "Transport", symbol: "tram.fill", color: .accentColor, limit: 200_00), Sign(name: "Fun", symbol: "star.fill", color: .purple, limit: 200_00),
        Sign(name: "Health", symbol: "heart.fill", color: .orange, limit: 150_00), Sign(name: "Bills", symbol: "bolt.fill", color: .red, limit: 200_00), Sign(name: "Other", symbol: "ellipsis", color: .gray),
    ]
    static let sources = [
        Sign(name: "Client", symbol: "briefcase.fill", color: .accentColor), Sign(name: "Salary", symbol: "banknote.fill", color: .green), Sign(name: "Gift", symbol: "gift.fill", color: .red),
        Sign(name: "Refund", symbol: "arrow.uturn.backward", color: .orange), Sign(name: "Sale", symbol: "bag.fill", color: .purple), Sign(name: "Other", symbol: "ellipsis", color: .gray),
    ]
    static let reasons = [
        Sign(name: "Trip", symbol: "airplane", color: .accentColor), Sign(name: "Home", symbol: "house.fill", color: .green), Sign(name: "Car", symbol: "car.fill", color: .orange),
        Sign(name: "Gift", symbol: "gift.fill", color: .red), Sign(name: "Camera", symbol: "camera.fill", color: .purple), Sign(name: "Person", symbol: "person.fill", color: .indigo),
    ]
}

struct Account: Identifiable {
    let name: String, satin: ImageResource, last: String, until: String
    var amount: Cents
    var id: String { name }
}

struct Pot: Identifiable {
    let name: String, symbol: String, color: Color, date: Date, paid: Cents, total: Cents
    var id: String { name }
    var monthly: Cents { (total - paid) / Self.months(until: date) }
    static func months(until date: Date) -> Int { max(1, Calendar.book.dateComponents([.month], from: Calendar.book.startOfMonth(.today), to: Calendar.book.startOfMonth(date)).month ?? 1) }
}

struct Entry: Identifiable {
    let id = UUID()
    /// Of September.
    let day: Int
    let name: String, symbol: String, amount: Cents, account: Account.ID
    var category: Sign.ID?
    var isTransfer = false
    var dayName: String { day == 20 ? "Today" : "\(day) Sep" }
}

/// A part of a bar.
struct Share: Identifiable, Equatable { let id: String, color: Color, amount: Cents }

/// What the payment sheet hands over.
struct Payment { let kind: Kind, amount: Cents, name: String, account: Account.ID, to: Account.ID, about: Sign, date: Date }

/// The numbers agree with each other: what is spent, the budget, the receipt and the balance all come from the entries.
@Observable
final class Book {
    private(set) var accounts = [
        Account(name: "Nest Egg", satin: .satinGreen, last: "2207", until: "11/30", amount: 984_52),
        Account(name: "Business", satin: .satinBlue, last: "7719", until: "04/31", amount: 858_23),
        Account(name: "Personal", satin: .satinOrange, last: "4821", until: "09/29", amount: 598_13),
    ]
    private(set) var goals = [Pot(name: "Trip to Japan", symbol: "airplane", color: .red, date: .on(2027, 9, 21), paid: 1_250_00, total: 5_000_00)]
    private(set) var debts = [Pot(name: "Loan from Alex", symbol: "person.fill", color: .indigo, date: .on(2027, 3, 1), paid: 300_00, total: 900_00)]
    private(set) var entries = [
        Entry(day: 20, name: "Vinyl Room", symbol: "music.note", amount: -41_00, account: "Personal", category: "Fun"),
        Entry(day: 19, name: "Studio North", symbol: "arrow.down.left", amount: 371_42, account: "Business"),
        Entry(day: 18, name: "Green Market", symbol: "cart.fill", amount: -54_20, account: "Personal", category: "Home"),
        Entry(day: 17, name: "Night Train", symbol: "tram.fill", amount: -48_00, account: "Business", category: "Transport"),
        Entry(day: 15, name: "From Personal", symbol: "arrow.down.left", amount: 60_00, account: "Nest Egg", isTransfer: true),
        Entry(day: 15, name: "To Nest Egg", symbol: "arrow.up.right", amount: -60_00, account: "Personal", isTransfer: true),
        Entry(day: 14, name: "Swim Club", symbol: "figure.pool.swim", amount: -32_00, account: "Personal", category: "Health"),
        Entry(day: 12, name: "City Tram", symbol: "tram.fill", amount: -32_00, account: "Personal", category: "Transport"),
        Entry(day: 10, name: "Corner Cinema", symbol: "film.fill", amount: -24_00, account: "Personal", category: "Fun"),
        Entry(day: 8, name: "Hardware & Sons", symbol: "hammer.fill", amount: -35_80, account: "Personal", category: "Home"),
        Entry(day: 5, name: "Pharmacy", symbol: "cross.case.fill", amount: -18_00, account: "Personal", category: "Health"),
        Entry(day: 2, name: "Internet", symbol: "wifi", amount: -23_00, account: "Business", category: "Bills"),
        Entry(day: 1, name: "Phone Plan", symbol: "phone.fill", amount: -19_50, account: "Business", category: "Bills"),
        Entry(day: 1, name: "From Business", symbol: "arrow.down.left", amount: 120_00, account: "Nest Egg", isTransfer: true),
        Entry(day: 1, name: "To Nest Egg", symbol: "arrow.up.right", amount: -120_00, account: "Business", isTransfer: true),
    ]
    let saved = [Share(id: "Nest Egg", color: .accentColor, amount: 192_00), Share(id: "Business", color: .orange, amount: 168_00), Share(id: "Personal", color: .green, amount: 60_00)]
    static let limit = Sign.categories.reduce(0) { $0 + $1.limit }, daysLeft = 10

    var balance: Cents { accounts.reduce(0) { $0 + $1.amount } }
    /// What the month has brought.
    var change: Cents { entries.reduce(0) { $0 + $1.amount } }

    func spent(in month: Month) -> [Share] {
        switch month {
        case .july: Self.shares(["Home": 141_30, "Transport": 64_00, "Fun": 160_00, "Health": 20_00, "Bills": 42_50])
        case .august: Self.shares(["Home": 186_40, "Transport": 122_00, "Fun": 120_00, "Health": 37_80, "Bills": 42_50])
        case .september: Self.shares(entries.reduce(into: [:]) { if let category = $1.category { $0[category, default: 0] -= $1.amount } })
        }
    }
    private static func shares(_ amounts: [Sign.ID: Cents]) -> [Share] { Sign.categories.compactMap { sign in amounts[sign.id].map { Share(id: sign.id, color: sign.color, amount: $0) } } }

    /// Writes the payment down and says what can be taken back.
    func pay(_ p: Payment) -> [Entry] {
        let day = Calendar.book.component(.day, from: p.date), name = p.name.isEmpty ? p.about.name : p.name
        let new = switch p.kind {
        case .income: [Entry(day: day, name: name, symbol: p.about.symbol, amount: p.amount, account: p.account)]
        case .expense: [Entry(day: day, name: name, symbol: p.about.symbol, amount: -p.amount, account: p.account, category: p.about.id)]
        case .transfer: [Entry(day: day, name: "To \(p.to)", symbol: "arrow.up.right", amount: -p.amount, account: p.account, isTransfer: true), Entry(day: day, name: "From \(p.account)", symbol: "arrow.down.left", amount: p.amount, account: p.to, isTransfer: true)]
        }
        entries.insert(contentsOf: new, at: entries.firstIndex { $0.day <= day } ?? entries.endIndex)
        move(new, by: 1)
        return new
    }
    func undo(_ made: [Entry]) {
        let ids = Set(made.map(\.id)), here = entries.filter { ids.contains($0.id) }        // a second tap finds nothing
        entries.removeAll { ids.contains($0.id) }
        move(here, by: -1)
    }
    private func move(_ made: [Entry], by sign: Int) { for entry in made { if let i = accounts.firstIndex(where: { $0.id == entry.account }) { accounts[i].amount += sign * entry.amount } } }

    func addGoal(_ pot: Pot) { goals.append(pot) }
    func addDebt(_ pot: Pot) { debts.append(pot) }
}

enum Month: String, CaseIterable, Identifiable {
    case july = "July", august = "August", september = "September"
    var id: Self { self }
    var number: Int { switch self { case .july: 7; case .august: 8; case .september: 9 } }
    var before: Month? { switch self { case .july: nil; case .august: .july; case .september: .august } }
}

extension Calendar {
    /// The book counts in this calendar, whichever one the iPhone shows.
    static let book = Calendar(identifier: .gregorian)
    func startOfMonth(_ date: Date) -> Date { self.date(from: dateComponents([.year, .month], from: date)) ?? date }
}
extension Date {
    static func on(_ year: Int, _ month: Int, _ day: Int) -> Date { Calendar.book.date(from: DateComponents(year: year, month: month, day: day)) ?? .now }
    /// Everything on the screens happens in September 2026.
    static let today = on(2026, 9, 20)
}
extension [Share] { var total: Cents { reduce(0) { $0 + $1.amount } } }
