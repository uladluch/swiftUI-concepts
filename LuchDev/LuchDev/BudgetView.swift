import SwiftUI

/// The month as a receipt that comes out of a strap of leather. The other two months lie behind it.
struct BudgetView: View {
    @Environment(Book.self) private var book
    @Environment(\.isHidden) private var isHidden
    @State private var month = Month.september

    var body: some View {
        let spent = book.spent(in: month)
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Picker("Month", selection: $month) { ForEach(Month.allCases) { Text($0.rawValue) } }.pickerStyle(.segmented)
                    Printer(month: month)
                    CardGroup(LocalizedStringKey(month.rawValue)) { Pair { left(spent.total); ThreeMonths(month: $month) } }.arrives()
                    CardGroup("Limits", note: spent.max { $0.amount < $1.amount }.map { "Most on \($0.id)" }) { Lines(of: Sign.categories.filter { $0.limit > 0 }) { limit($0, spent: spent.first { [id = $0.id] in $0.id == id }) } }.arrives(1)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .navigationTitle("Budget")
            .toolbarTitleDisplayMode(.inlineLarge)
        }
    }

    private func left(_ total: Cents) -> some View {
        let left = Book.limit - total, isNow = month == .september, isOver = left < 0
        return VStack(alignment: .leading, spacing: 8) {
            Text(isOver ? "Over the limit" : isNow ? "Left to spend" : "Left over").font(.footnote).foregroundStyle(.secondary).line(18)
            AmountText(abs(left)).font(.title3).line(25)
            HStack(spacing: 4) {
                if isNow && !isOver { Money(left / Book.daysLeft).fontWeight(.semibold).foregroundStyle(.primary); Text("a day") } else { Text("out of"); Text(Book.limit.parts.whole).fontWeight(.semibold).foregroundStyle(.primary) }
            }
            .font(.footnote).foregroundStyle(.secondary).line(18)
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .card()
    }
    private func limit(_ sign: Sign, spent: Share?) -> some View {
        HStack(spacing: 12) {
            Tile(symbol: sign.symbol, color: sign.color)
            VStack(spacing: 7) {
                HStack { Text(sign.name); Spacer(); HStack(spacing: 0) { AmountText(spent?.amount ?? 0); Text(" of \(sign.limit / 100)").foregroundStyle(.secondary) } }.font(.subheadline)
                Track(shares: spent.map { [$0] } ?? [], limit: sign.limit)
            }
        }
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }
}

private struct ThreeMonths: View {
    @Environment(Book.self) private var book
    @Binding var month: Month

    var body: some View {
        let totals = Month.allCases.map { (month: $0, total: book.spent(in: $0).total) }, high = max(1, totals.map(\.total).max() ?? 1)
        VStack(alignment: .leading, spacing: 8) {
            Text("Three months").font(.footnote).foregroundStyle(.secondary).line(18)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(totals, id: \.month) { item in
                    let isChosen = item.month == month
                    Button { month = item.month } label: {
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 6, style: .continuous).fill(isChosen ? AnyShapeStyle(.tint) : AnyShapeStyle(.fill)).frame(height: max(6, CGFloat(item.total) / CGFloat(high) * 50))
                            Text(item.month.rawValue.prefix(3)).font(.caption2).foregroundStyle(isChosen ? .primary : .secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 68, alignment: .bottom)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.month.rawValue)
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
                }
            }
        }
        .animation(.smooth, value: month)
        .animation(.smooth, value: high)
        .card()
    }
}

private struct Printer: View {
    @Environment(Book.self) private var book
    @Environment(\.dye) private var dye
    @Environment(\.accessibilityReduceMotion) private var isStill
    let month: Month
    @State private var prints = 0
    @State private var isLaid = false

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(stops: [.init(color: Color(.secondarySystemBackground), location: 0.35), .init(color: Color(.systemBackground), location: 1)], startPoint: .top, endPoint: .bottom).padding(.top, 29)   // goes over into the page
            ForEach(Month.allCases.filter { $0 != month }.enumerated(), id: \.offset) { i, old in
                Receipt(month: old, shares: book.spent(in: old), note: note(old), isOld: true)
                    .shadow(color: .black.opacity(0.16), radius: 3, y: 3)
                    .padding(.horizontal, 46)
                    .rotationEffect(.degrees(isLaid ? (i == 0 ? -6.5 : 5.5) : 0))
                    .offset(x: isLaid ? (i == 0 ? -14 : 15) : 0, y: 47 + (i == 0 ? 4 : 0))
            }
            .accessibilityHidden(true)
            strap
            Receipt(month: month, shares: book.spent(in: month), note: note(month))
                .keyframeAnimator(initialValue: 0.0, trigger: prints) { [isStill] view, hidden in view.visualEffect { content, space in content.offset(y: isStill ? 0 : -space.size.height * hidden) } } keyframes: { _ in
                    // Line by line, with a stop after each.
                    MoveKeyframe(1); LinearKeyframe(0.86, duration: 0.15); LinearKeyframe(0.86, duration: 0.05); LinearKeyframe(0.66, duration: 0.18); LinearKeyframe(0.66, duration: 0.05); LinearKeyframe(0.44, duration: 0.17); LinearKeyframe(0.44, duration: 0.05)
                    LinearKeyframe(0.22, duration: 0.18); LinearKeyframe(0.22, duration: 0.05); LinearKeyframe(-0.01, duration: 0.25); LinearKeyframe(0, duration: 0.12)
                }
                .overlay(alignment: .top) { LinearGradient(colors: [.black.opacity(0.36), .clear], startPoint: .top, endPoint: .bottom).frame(height: 14) }       // the shade of the slit
                .padding(.bottom, 14)
                .clipped()
                .shadow(color: .black.opacity(0.18), radius: 8, y: 7)
                .padding(.horizontal, 40)
                .padding(.top, 35)
        }
        .objectType()
        .onAppear(perform: run)
        .onChange(of: month) { isLaid = false; run() }
        .sensoryFeedback(.impact(weight: .light), trigger: prints)
    }
    private func run() { prints += 1; withAnimation(.smooth(duration: 0.7)) { isLaid = true } }

    private var strap: some View {
        Image(dye.strap).resizable().frame(height: 58).shadow(color: .black.opacity(0.22), radius: 7, y: 5)
            .overlay(alignment: .bottom) { Capsule().fill(Color(white: 0.04).shadow(.inner(color: .black, radius: 1, y: 1.5))).frame(height: 6).shadow(color: .white.opacity(0.3), radius: 0, y: 1).padding(.horizontal, 26).padding(.bottom, 19) }
            .accessibilityHidden(true)
    }
    private func note(_ month: Month) -> LocalizedStringKey {
        let total = book.spent(in: month).total
        guard let before = month.before else { return total > Book.limit ? "\((total - Book.limit).money) over the limit" : "\((Book.limit - total).money) under the limit" }
        let less = book.spent(in: before).total - total
        return less >= 0 ? "\(less.money) less than in \(before.rawValue)" : "\((-less).money) more than in \(before.rawValue)"
    }
}

/// The paper keeps its color in the dark, only dimmer. The total stands in the number under the bars.
private struct Receipt: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.isHidden) private var isHidden
    let month: Month
    let shares: [Share]
    let note: LocalizedStringKey
    var isOld = false

    var body: some View {
        let paper = scheme == .dark ? (isOld ? Color(red: 0.74, green: 0.73, blue: 0.69) : Color(red: 0.91, green: 0.90, blue: 0.86)) : (isOld ? Color(red: 0.945, green: 0.933, blue: 0.906) : Color(red: 0.988, green: 0.984, blue: 0.973)), total = shares.total
        VStack(spacing: 8) {
            Mark(size: 36)
            Text("\(month.rawValue) 2026").fontWeight(.semibold)
            rule
            VStack(spacing: 5) { ForEach(shares) { line($0.id, $0.amount) } }
            rule
            HStack { Text("Total"); Spacer(); Money(total) }.font(.system(size: 17, weight: .semibold, design: .monospaced))
            Group { if isHidden { Text("The amounts are hidden") } else { Text(note) } }.font(.system(size: 12, design: .monospaced)).opacity(0.7).lineLimit(1).minimumScaleFactor(0.7)
            Bars(turn: total / 100 % Bars.widths.count).frame(width: 190, height: 36).padding(.top, 8).accessibilityHidden(true)
            Text("2026 0\(month.number) \(isHidden ? "••••••" : total.formatted(.number.grouping(.never).precision(.integerLength(6))))").font(.system(size: 12, design: .monospaced)).opacity(0.7).accessibilityHidden(true)
        }
        .font(.system(size: 13, design: .monospaced))
        .foregroundStyle(Color(red: 0.17, green: 0.16, blue: 0.15))
        .padding(.init(top: 20, leading: 18, bottom: 22, trailing: 18))
        .background { Paper().fill(paper) }
    }
    private var rule: some View { Dashes().stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 3])).frame(height: 1).opacity(0.35).padding(.vertical, 1) }
    private func line(_ name: String, _ amount: Cents) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) { Text(name); Dashes().stroke(style: StrokeStyle(lineWidth: 1, dash: [1, 2])).frame(height: 1).opacity(0.4); Money(amount) }.lineLimit(1).accessibilityElement(children: .combine)
    }
}
private nonisolated struct Dashes: Shape { func path(in rect: CGRect) -> Path { Path { $0.move(to: CGPoint(x: rect.minX, y: rect.midY)); $0.addLine(to: CGPoint(x: rect.maxX, y: rect.midY)) } } }
/// Torn off along a row of teeth, five points deep below its frame.
private nonisolated struct Paper: Shape {
    func path(in rect: CGRect) -> Path {
        let teeth = 28, step = rect.width / CGFloat(teeth)
        return Path { p in
            p.move(to: rect.origin); p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY)); p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            for i in 0..<teeth { let x = rect.maxX - CGFloat(i) * step; p.addLine(to: CGPoint(x: x - step / 2, y: rect.maxY + 5)); p.addLine(to: CGPoint(x: x - step, y: rect.maxY)) }
            p.closeSubpath()
        }
    }
}
private nonisolated struct Bars: Shape {
    static let widths = [2, 1, 1, 3, 1, 2, 1, 1, 2, 3, 1, 1, 3, 2, 1, 1, 2, 1, 3, 1, 2, 2, 1, 3, 1, 1, 2, 1, 1, 3, 2, 1, 2, 1, 3, 1, 1, 2, 1, 2]
    /// Every total has its own bars.
    let turn: Int
    func path(in rect: CGRect) -> Path {
        let all = Self.widths[turn...] + Self.widths[..<turn], unit = rect.width / CGFloat(Self.widths.reduce(0, +)); var x = rect.minX
        return Path { p in for (i, w) in all.enumerated() { let width = CGFloat(w) * unit; if i.isMultiple(of: 2) { p.addRect(CGRect(x: x, y: rect.minY, width: width, height: rect.height)) }; x += width } }
    }
}
