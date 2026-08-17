import AppIntents
import SwiftUI
import WidgetKit

enum SmartContentOption: String, AppEnum {
    case all, renewals, trials, returns, considering
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Content"
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .all: "All", .renewals: "Renewals", .trials: "Trials", .returns: "Returns", .considering: "Considering"
    ]
}

enum SmartPeriodOption: String, AppEnum {
    case sevenDays, thirtyDays, thisMonth
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Period"
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .sevenDays: "7 days", .thirtyDays: "30 days", .thisMonth: "This month"
    ]
}

struct SmartWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Smart Widget"
    static let description = IntentDescription("Choose the purchase information that matters to you.")

    @Parameter(title: "Content", default: .all) var content: SmartContentOption
    @Parameter(title: "Period", default: .sevenDays) var period: SmartPeriodOption
}

struct SmartWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
    let configuration: SmartWidgetIntent
}

struct SmartWidgetProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SmartWidgetEntry {
        .init(date: Date(), snapshot: .empty, configuration: SmartWidgetIntent())
    }

    func snapshot(for configuration: SmartWidgetIntent, in context: Context) async -> SmartWidgetEntry {
        entry(configuration)
    }

    func timeline(for configuration: SmartWidgetIntent, in context: Context) async -> Timeline<SmartWidgetEntry> {
        let entry = entry(configuration)
        let next = Calendar.current.date(byAdding: .hour, value: 6, to: entry.date) ?? entry.date.addingTimeInterval(21600)
        return Timeline(entries: [entry], policy: .after(next))
    }

    private func entry(_ configuration: SmartWidgetIntent) -> SmartWidgetEntry {
        let snapshot = WidgetDataStore().load()
        let content = WidgetContentFilter(rawValue: configuration.content.rawValue) ?? .all
        let period = WidgetPeriod(rawValue: configuration.period.rawValue) ?? .sevenDays
        let filtered = snapshot.filtered(content: content, period: period)
        return SmartWidgetEntry(
            date: Date(),
            snapshot: WidgetSnapshot(generatedAt: snapshot.generatedAt, upcoming: filtered, considering: snapshot.considering, recurringTotals: snapshot.recurringTotals, privacyLevel: snapshot.privacyLevel),
            configuration: configuration
        )
    }
}

struct SmartWidget: Widget {
    let kind = WidgetConstants.smartKind

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SmartWidgetIntent.self, provider: SmartWidgetProvider()) { entry in
            BeforeBuyWidgetView(entry: BeforeBuyEntry(date: entry.date, snapshot: entry.snapshot), mode: entry.configuration.content == .considering ? .considering : .smart)
        }
        .configurationDisplayName("BeforeBuy Smart")
        .description("Configure the content and time period you care about.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
