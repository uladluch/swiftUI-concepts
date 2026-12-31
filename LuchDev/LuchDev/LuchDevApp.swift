import SwiftUI

@main
struct LuchDevApp: App {
    @State private var book = Book()
    var body: some Scene { WindowGroup { RootView().environment(book) } }
}

enum Screen: Hashable { case home, budget, profile, add }
enum Draft: Hashable, Identifiable { case payment(Kind, from: Account.ID), goal, debt; var id: Self { self } }
enum Look: String, CaseIterable, Identifiable {
    case automatic = "Automatic", light = "Light", dark = "Dark"
    var id: Self { self }
    var scheme: ColorScheme? { switch self { case .automatic: nil; case .light: .light; case .dark: .dark } }
}

struct RootView: View {
    @Environment(Book.self) private var book
    @AppStorage("dye") private var dye = Dye.ocean
    @AppStorage("look") private var look = Look.automatic
    @AppStorage("isHidden") private var isHidden = false
    @AppStorage("tellsPayments") private var tellsPayments = true
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOver
    @State private var screen = Screen.home
    @State private var draft: Draft?
    /// The card that is out of the wallet.
    @State private var opened: Account.ID?
    @State private var notice: Notice?

    var body: some View {
        // The plus is a tab only by its place: it opens a sheet over the tab that is open.
        TabView(selection: Binding { screen } set: { if $0 == .add { plus() } else { screen = $0 } }) {
            Tab("Home", systemImage: "house.fill", value: .home) { HomeView(isHidden: $isHidden, draft: $draft, opened: $opened) }
            Tab("Budget", systemImage: "chart.pie.fill", value: .budget) { BudgetView() }
            Tab("Profile", systemImage: "person.fill", value: .profile) {
                ProfileView(dye: $dye, look: $look, isHidden: $isHidden, tellsPayments: $tellsPayments) { opened = $0; screen = .home }
            }
            Tab("Add", systemImage: "plus", value: .add, role: .prominent) { Color.clear }
        }
        .overlay { PlusButton(action: plus) }
        .overlay(alignment: .top) { if let notice { NoticeView(notice: notice) { book.undo(notice.entries); close() }.transition(.move(edge: .top).combined(with: .opacity)).id(notice.id) } }
        .task(id: notice?.id) {
            guard let notice else { return }
            AccessibilityNotification.Announcement("\(notice.entries[0].name) added. Undo is at the top.").post()
            guard (try? await Task.sleep(for: .seconds(isVoiceOver ? 30 : 4.5))) != nil else { return }
            close()
        }
        .sheet(item: $draft) { draft in
            switch draft {
            case .payment(let kind, let account): PaymentSheet(kind: kind, account: account, done: pay)
            case .goal: PotSheet(title: "New Goal", taken: book.goals.map(\.name), add: book.addGoal)
            case .debt: PotSheet(title: "New Debt", isDebt: true, taken: book.debts.map(\.name), add: book.addDebt)
            }
        }
        .environment(\.dye, dye)
        .environment(\.isHidden, isHidden)
        .preferredColorScheme(look.scheme)
        .sensoryFeedback(.success, trigger: notice?.id) { $1 != nil }
    }

    /// A card in the hand pays.
    private func plus() { draft = .payment(.expense, from: (screen == .home ? opened : nil) ?? "Personal") }
    private func pay(_ payment: Payment) {
        let made = book.pay(payment)
        withAnimation(.bouncy.delay(0.3)) { notice = tellsPayments ? Notice(payment: payment, entries: made) : nil }
    }
    private func close() { withAnimation(.smooth) { notice = nil } }
}

/// A word about the payment, with a way back.
private struct Notice: Identifiable { let id = UUID(), payment: Payment, entries: [Entry] }
private struct NoticeView: View {
    let notice: Notice
    let undo: () -> Void

    var body: some View {
        let p = notice.payment, isTransfer = p.kind == .transfer
        HStack(spacing: 12) {
            Tile(symbol: isTransfer ? p.kind.symbol : p.about.symbol, color: isTransfer ? .accentColor : p.about.color)
            VStack(alignment: .leading, spacing: 2) {
                Text(isTransfer ? "\(p.account) to \(p.to)" : notice.entries[0].name).font(.subheadline.weight(.semibold))
                HStack(spacing: 4) { if isTransfer { Money(p.amount) } else { Money(notice.entries[0].amount, isSigned: true); Text("· \(p.account)") } }.font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Undo", action: undo).font(.body.weight(.medium))
        }
        .padding(.init(top: 10, leading: 12, bottom: 10, trailing: 16))
        .glassEffect(.regular.tint(Color(.systemBackground).opacity(0.7)).interactive(), in: .rect(cornerRadius: 26))
        .shadow(color: .black.opacity(0.1), radius: 16, y: 6)
        .padding(.horizontal, 12)
        .accessibilityElement(children: .contain)
    }
}

/// iOS 27 has no color for a prominent tab. This lies exactly over it and takes the tap; VoiceOver reads the tab below.
private struct PlusButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus").font(.system(size: 24, weight: .medium)).foregroundStyle(.white).frame(width: 62, height: 62).contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(Color(.plus)).interactive(), in: .circle)
        .background { Circle().fill(Color(.plus)).padding(6).shadow(color: Color(.plus).opacity(0.6), radius: 9, y: 8) }
        .padding(21)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
