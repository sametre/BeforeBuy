import SwiftUI
import WidgetKit

struct BeforeBuyEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct BeforeBuyProvider: TimelineProvider {
    func placeholder(in context: Context) -> BeforeBuyEntry { .init(date: Date(), snapshot: .empty) }

    func getSnapshot(in context: Context, completion: @escaping (BeforeBuyEntry) -> Void) {
        completion(.init(date: Date(), snapshot: WidgetDataStore().load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BeforeBuyEntry>) -> Void) {
        let now = Date()
        let entry = BeforeBuyEntry(date: now, snapshot: WidgetDataStore().load())
        let next = Calendar.current.nextDate(after: now, matching: DateComponents(hour: 0, minute: 1), matchingPolicy: .nextTime) ?? now.addingTimeInterval(21600)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

enum WidgetMode { case upcoming, monthly, trial, returns, considering, smart, lock }

struct BeforeBuyWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: BeforeBuyEntry
    let mode: WidgetMode

    var body: some View {
        Group {
            if mode == .monthly { monthlyView }
            else if mode == .considering { consideringView }
            else { deadlineView }
        }
        .containerBackground(for: .widget) { background }
        .widgetURL(destinationURL)
    }

    private var filteredDeadlines: [WidgetDeadlineSnapshot] {
        switch mode {
        case .trial: entry.snapshot.upcoming.filter { $0.type == .trial }
        case .returns: entry.snapshot.upcoming.filter { $0.type == .returnWindow }
        case .monthly: entry.snapshot.upcoming.filter { $0.type == .renewal }
        default: entry.snapshot.upcoming
        }
    }

    private var deadlineView: some View {
        let items = Array(filteredDeadlines.prefix(family == .systemSmall ? 1 : 3))
        return VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.caption.bold()).foregroundStyle(.secondary)
            if let first = items.first {
                if family == .accessoryCircular {
                    Image(systemName: symbol).font(.headline)
                    Text(dayLabel(first)).font(.caption2.bold())
                } else if family == .accessoryInline {
                    Text("\(items.count) \(title.lowercased())")
                } else {
                    ForEach(items) { item in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(dayLabel(item)).font(.headline).monospacedDigit()
                            Text(displayName(item)).font(.subheadline.weight(.semibold)).lineLimit(1)
                            if entry.snapshot.privacyLevel == .full, let amount = formatted(item.amount, item.currencyCode) {
                                Text(amount).font(.caption).monospacedDigit()
                            }
                        }
                        if item.id != items.last?.id { Divider() }
                    }
                }
            } else {
                Spacer()
                Label("All clear", systemImage: "checkmark.circle")
                    .font(.headline)
                Text("Nothing needs attention soon.").font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }

    private var monthlyView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("TRACKED THIS MONTH").font(.caption.bold()).foregroundStyle(.secondary)
            if entry.snapshot.recurringTotals.count == 1, let total = entry.snapshot.recurringTotals.first {
                Text(formatted(total.value, total.key) ?? "—").font(.title2.bold()).monospacedDigit()
            } else {
                Text("\(filteredDeadlines.count) upcoming payments").font(.title3.bold())
            }
            Text("Tracked recurring cost").font(.caption).foregroundStyle(.secondary)
            Spacer()
        }
    }

    private var consideringView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONSIDERING").font(.caption.bold()).foregroundStyle(.secondary)
            if let item = entry.snapshot.considering.first {
                Text(item.productName ?? item.merchant ?? "Purchase").font(.headline).lineLimit(2)
                if let amount = formatted(item.amount, item.currencyCode) { Text(amount).font(.title3.bold()).monospacedDigit() }
                Text(item.createdAt, style: .relative).font(.caption).foregroundStyle(.secondary)
            } else {
                Label("Nothing pending", systemImage: "checkmark.circle").font(.headline)
            }
            Spacer()
        }
    }

    private var background: some View {
        LinearGradient(colors: [.orange.opacity(0.15), .purple.opacity(0.10), .cyan.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var title: String {
        switch mode { case .trial: "TRIALS"; case .returns: "RETURNS"; case .lock: "UPCOMING"; default: "BEFOREBUY" }
    }
    private var symbol: String { mode == .trial ? "hourglass" : mode == .returns ? "arrow.uturn.left" : "calendar.badge.clock" }
    private var destinationURL: URL { filteredDeadlines.first.map { BeforeBuyDeepLink.purchase($0.purchaseID).url } ?? BeforeBuyDeepLink.upcoming.url }
    private func displayName(_ item: WidgetDeadlineSnapshot) -> String { entry.snapshot.privacyLevel == .minimal ? item.type.rawValue : item.merchant ?? item.productName ?? item.type.rawValue }
    private func dayLabel(_ item: WidgetDeadlineSnapshot) -> String {
        let days = item.daysRemaining(from: entry.date)
        return days < 0 ? "Overdue" : days == 0 ? "Today" : days == 1 ? "Tomorrow" : "\(days) days"
    }
    private func formatted(_ amount: Decimal?, _ code: String?) -> String? {
        guard let amount, let code else { return nil }
        return amount.formatted(.currency(code: code))
    }
}

private struct BBWidget: Widget {
    let kind: String
    let name: LocalizedStringKey
    let description: LocalizedStringKey
    let mode: WidgetMode
    let families: [WidgetFamily]

    init(kind: String, name: LocalizedStringKey, description: LocalizedStringKey, mode: WidgetMode, families: [WidgetFamily]) {
        self.kind = kind
        self.name = name
        self.description = description
        self.mode = mode
        self.families = families
    }

    init() {
        self.init(
            kind: WidgetConstants.upcomingKind,
            name: "BeforeBuy Upcoming",
            description: "See what needs attention soon.",
            mode: .upcoming,
            families: [.systemSmall, .systemMedium]
        )
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BeforeBuyProvider()) { BeforeBuyWidgetView(entry: $0, mode: mode) }
            .configurationDisplayName(name).description(description).supportedFamilies(families)
    }
}

@main
struct BeforeBuyWidgetBundle: WidgetBundle {
    var body: some Widget {
        BBWidget(kind: WidgetConstants.upcomingKind, name: "BeforeBuy Upcoming", description: "See what needs attention soon.", mode: .upcoming, families: [.systemSmall, .systemMedium, .systemLarge])
        BBWidget(kind: WidgetConstants.monthlyKind, name: "Monthly Cost", description: "See tracked recurring payments.", mode: .monthly, families: [.systemSmall, .systemMedium])
        BBWidget(kind: WidgetConstants.trialKind, name: "Trial Tracker", description: "Keep an eye on active trials.", mode: .trial, families: [.systemSmall, .systemMedium])
        BBWidget(kind: WidgetConstants.returnKind, name: "Return Window", description: "Never miss a return deadline.", mode: .returns, families: [.systemSmall, .systemMedium])
        BBWidget(kind: WidgetConstants.consideringKind, name: "Considering", description: "Review purchases you are considering.", mode: .considering, families: [.systemSmall, .systemMedium])
        SmartWidget()
        BBWidget(kind: WidgetConstants.lockScreenKind, name: "BeforeBuy Lock Screen", description: "Glance at your next deadline.", mode: .lock, families: [.accessoryCircular, .accessoryRectangular, .accessoryInline])
        AnalyzePurchaseControl()
        OpenUpcomingControl()
    }
}
