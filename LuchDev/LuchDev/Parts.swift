import SwiftUI

/// A gray group with a header and white cards in it.
struct CardGroup<Header: View, Cards: View>: View {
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
extension CardGroup where Header == GroupTitle {
    init(_ title: LocalizedStringKey, count: Int? = nil, note: String? = nil, @ViewBuilder cards: () -> Cards) { self.init(header: { GroupTitle(title: title, count: count, note: note) }, cards: cards) }
}
struct GroupTitle: View {
    let title: LocalizedStringKey
    var count: Int?
    var note: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(title).font(.headline).accessibilityAddTraits(.isHeader)
            if let count { Text("(\(count))").font(.subheadline).foregroundStyle(.secondary) }
            Spacer()
            if let note { Text(note).font(.subheadline).foregroundStyle(.secondary).padding(.trailing, 4) }
        }
    }
}

/// Two cards side by side, or one under the other when the text is large.
struct Pair<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    @ViewBuilder let content: Content
    var body: some View { (size.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 4))) { content }.fixedSize(horizontal: false, vertical: true) }
}

extension View {
    func card(_ vertical: CGFloat = 16) -> some View { padding(.horizontal, 12).padding(.vertical, vertical).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading).background(Color(.tertiarySystemBackground), in: .rect(cornerRadius: 16)) }
    /// The line height of the text style in the design. SwiftUI gives one line of text only the height of its letters.
    func line(_ height: CGFloat) -> some View { frame(minHeight: height) }
    /// Comes in from below, one after another.
    func arrives(_ place: Int = 0) -> some View { modifier(Arrival(place: place)) }
}
private struct Arrival: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var isStill
    let place: Int
    @State private var isHere = false
    func body(content: Content) -> some View { content.opacity(isHere ? 1 : 0).offset(y: isHere || isStill ? 0 : 26).onAppear { withAnimation(.smooth(duration: 0.5).delay(Double(place) * 0.06)) { isHere = true } } }
}

/// An amount in one tone.
struct Money: View {
    @Environment(\.isHidden) private var isHidden
    let amount: Cents
    var isSigned = false
    init(_ amount: Cents, isSigned: Bool = false) { self.amount = amount; self.isSigned = isSigned }
    var body: some View { Text(isHidden ? "$ ••••" : isSigned ? amount.signed : amount.money).monospacedDigit().contentTransition(.numericText(value: Double(amount))).animation(.snappy, value: amount) }
}
/// An amount whose cents are lighter than the rest.
struct AmountText: View {
    @Environment(\.isHidden) private var isHidden
    let amount: Cents
    init(_ amount: Cents) { self.amount = amount }
    var body: some View { Self.text(amount, isHidden: isHidden).monospacedDigit().contentTransition(.numericText(value: Double(amount))).animation(.snappy, value: amount) }

    static func text(_ amount: Cents, isHidden: Bool) -> Text { isHidden ? Text("$ ••••").fontWeight(.semibold) : Text("\(Text("\(amount.parts.whole).").fontWeight(.semibold))\(Text(amount.parts.cents).foregroundStyle(.secondary))") }
}

struct Track: View {
    let shares: [Share]
    let limit: Cents
    @State private var isFull = false

    var body: some View {
        GeometryReader { space in
            HStack(spacing: 1) { ForEach(shares) { $0.color.frame(width: isFull ? space.size.width * min(1, CGFloat($0.amount) / CGFloat(max(limit, 1))) : 0) } }
        }
        .frame(height: 8)
        .background(.fill.tertiary)
        .clipShape(.capsule)
        .animation(.smooth, value: shares)
        .onAppear { withAnimation(.smooth(duration: 0.8).delay(0.15)) { isFull = true } }
        .accessibilityHidden(true)
    }
}

/// A small square with a symbol.
struct Tile: View {
    let symbol: String
    var color: Color?
    var body: some View { Image(systemName: symbol).font(.system(size: 15)).foregroundStyle(color == nil ? Color.primary : .white).frame(width: 32, height: 32).background(color.map(AnyShapeStyle.init) ?? AnyShapeStyle(.fill.tertiary), in: .rect(cornerRadius: 9)).accessibilityHidden(true) }
}

/// Lines with a hairline between them.
struct Lines<Data: RandomAccessCollection, Line: View>: View where Data.Element: Identifiable {
    let of: Data
    var inset: CGFloat = 44
    @ViewBuilder let line: (Data.Element) -> Line

    var body: some View {
        VStack(spacing: 0) { ForEach(of) { item in line(item).frame(minHeight: 56).overlay(alignment: .top) { if item.id != of.first?.id { Divider().padding(.leading, inset) } } } }.card(4)
    }
}
struct EntryRow: View {
    let entry: Entry
    var body: some View {
        HStack(spacing: 12) {
            Tile(symbol: entry.symbol)
            VStack(alignment: .leading, spacing: 2) { Text(entry.name).font(.subheadline); Text(entry.category.map { "\(entry.dayName) · \($0)" } ?? entry.dayName).font(.footnote).foregroundStyle(.secondary) }
            Spacer()
            Money(entry.amount, isSigned: true).font(.subheadline.weight(.semibold)).foregroundStyle(entry.amount > 0 ? Color.green : .primary)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A row of round signs, one of them chosen.
struct Signs: View {
    let of: [Sign]
    @Binding var chosen: Sign

    var body: some View {
        HStack(spacing: 0) {
            ForEach(of) { sign in
                let isChosen = sign == chosen
                Button { chosen = sign } label: {
                    VStack(spacing: 5) {
                        Image(systemName: sign.symbol).font(.system(size: 19)).foregroundStyle(isChosen ? .white : .primary).frame(width: 46, height: 46).background(isChosen ? AnyShapeStyle(sign.color) : AnyShapeStyle(.fill.tertiary), in: .circle)
                        Text(sign.name).font(.caption2.weight(isChosen ? .semibold : .regular)).foregroundStyle(isChosen ? .primary : .secondary).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(.rect)
                }
                .buttonStyle(.press)
                .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
        }
        .animation(.snappy, value: chosen)
        .sensoryFeedback(.selection, trigger: chosen)
    }
}

/// Shrinks a little under the finger.
struct PressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.scaleEffect(configuration.isPressed ? 0.95 : 1).animation(.snappy, value: configuration.isPressed) }
}
extension ButtonStyle where Self == PressButtonStyle { static var press: PressButtonStyle { PressButtonStyle() } }
