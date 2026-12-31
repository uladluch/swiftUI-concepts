import SwiftUI

@main
struct LuchDevApp: App {
    @State private var book = Book()
    var body: some Scene { WindowGroup { RootView().environment(book) } }
}

enum Screen: Hashable { case home, budget, profile, add }

struct RootView: View {
    @State private var screen = Screen.home
    @State private var entry: Entry?

    var body: some View {
        // The plus is a tab only by its place: it opens a sheet over the tab that is open.
        TabView(selection: Binding { screen } set: { if $0 == .add { entry = .payment(.expense) } else { screen = $0 } }) {
            Tab("Home", systemImage: "house.fill", value: .home) { HomeView(entry: $entry) }
            Tab("Budget", systemImage: "chart.pie.fill", value: .budget) { BudgetView() }
            Tab("Profile", systemImage: "person.fill", value: .profile) { ProfileView() }
            Tab("Add", systemImage: "plus", value: .add, role: .prominent) { Color.clear }
        }
        .overlay { PlusButton { entry = .payment(.expense) } }
        .sheet(item: $entry) { EntrySheet(entry: $0).presentationDetents([.medium, .large]) }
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
