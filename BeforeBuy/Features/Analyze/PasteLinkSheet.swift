import SwiftUI

struct PasteLinkSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var link: String

    @FocusState private var isFocused: Bool
    @State private var didSubmit = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: BBSpacing.lg) {
                Text("Paste a product or checkout link and we'll analyze it.")
                    .font(.subheadline)
                    .foregroundStyle(BBColor.textSecondary)

                TextField("https://", text: $link)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($isFocused)

                if didSubmit {
                    BBEmptyState(
                        systemImage: "link.badge.plus",
                        title: String(localized: "Coming Soon"),
                        message: String(localized: "Link analysis isn't available yet. For now, take a screenshot of the page and analyze it instead.")
                    )
                }

                Spacer()

                BBPrimaryButton(
                    title: String(localized: "Analyze Link"),
                    isDisabled: link.trimmingCharacters(in: .whitespaces).isEmpty
                ) {
                    isFocused = false
                    withAnimation(BBMotion.gentle) { didSubmit = true }
                }
            }
            .padding(BBSpacing.lg)
            .background(BBColor.background)
            .navigationTitle("Paste Link")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task { isFocused = true }
        }
    }
}

#Preview {
    PasteLinkSheet(link: .constant(""))
}
