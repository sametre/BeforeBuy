import AppIntents
import SwiftUI
import WidgetKit

@available(iOS 18.0, *)
struct AnalyzePurchaseControl: ControlWidget {
    static let kind = "BeforeBuy.AnalyzeControl"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: OpenAnalyzeIntent()) {
                Label("Analyze Purchase", systemImage: "viewfinder")
            }
        }
        .displayName("Analyze Purchase")
        .description("Open BeforeBuy to analyze a purchase.")
    }
}

@available(iOS 18.0, *)
struct OpenUpcomingControl: ControlWidget {
    static let kind = "BeforeBuy.UpcomingControl"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: ShowUpcomingIntent()) {
                Label("Upcoming", systemImage: "calendar.badge.clock")
            }
        }
        .displayName("Upcoming")
        .description("Open your upcoming tracked deadlines.")
    }
}
