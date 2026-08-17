import SwiftUI

struct ReminderSheet: View {
    enum ReminderOffset: CaseIterable {
        case oneDayBefore, threeDaysBefore, sevenDaysBefore, custom

        var label: String {
            switch self {
            case .oneDayBefore: String(localized: "1 day before")
            case .threeDaysBefore: String(localized: "3 days before")
            case .sevenDaysBefore: String(localized: "7 days before")
            case .custom: String(localized: "Custom")
            }
        }
    }

    @Environment(\.dismiss) private var dismiss
    let referenceDate: Date
    let onCreate: () -> Void

    @State private var selectedOffset: ReminderOffset = .oneDayBefore
    @State private var customDate: Date

    init(referenceDate: Date, onCreate: @escaping () -> Void) {
        self.referenceDate = referenceDate
        self.onCreate = onCreate
        _customDate = State(initialValue: referenceDate)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: BBSpacing.xl) {
                VStack(alignment: .leading, spacing: BBSpacing.xs) {
                    Text(referenceDate, format: .dateTime.day().month(.wide))
                        .font(BBTypography.title1)
                        .foregroundStyle(BBColor.textPrimary)
                    Text("When should we remind you?")
                        .font(.subheadline)
                        .foregroundStyle(BBColor.textSecondary)
                }

                VStack(spacing: 0) {
                    ForEach(ReminderOffset.allCases, id: \.self) { offset in
                        Button {
                            withAnimation(BBMotion.quick) { selectedOffset = offset }
                        } label: {
                            HStack {
                                Text(offset.label)
                                    .foregroundStyle(BBColor.textPrimary)
                                Spacer()
                                Image(systemName: selectedOffset == offset ? "largecircle.fill.circle" : "circle")
                                    .foregroundStyle(selectedOffset == offset ? BBColor.brand : BBColor.textSecondary)
                            }
                            .padding(.vertical, BBSpacing.sm)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if offset != ReminderOffset.allCases.last {
                            Divider()
                        }
                    }
                }

                if selectedOffset == .custom {
                    DatePicker("Remind me on", selection: $customDate, displayedComponents: [.date])
                }

                Spacer()

                BBPrimaryButton(title: String(localized: "Create Reminder"), systemImage: "bell.badge", action: onCreate)
            }
            .padding(BBSpacing.lg)
            .background(BBColor.background)
            .navigationTitle("Remind Me")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    ReminderSheet(referenceDate: Date().addingTimeInterval(86400 * 5), onCreate: {})
}
