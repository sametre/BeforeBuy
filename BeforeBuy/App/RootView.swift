import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var router = AppRouter()

    var body: some View {
        TabView(selection: $router.selectedTab) {
            NavigationStack {
                HomeView(viewModel: HomeViewModel(purchaseRepository: container.purchaseRepository))
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(AppTab.home)

            NavigationStack {
                AnalyzeView(purchaseRepository: container.purchaseRepository)
            }
            .tabItem {
                Label("Analyze", systemImage: "viewfinder")
            }
            .tag(AppTab.analyze)

            NavigationStack {
                HistoryView(viewModel: HistoryViewModel(purchaseRepository: container.purchaseRepository))
            }
            .tabItem {
                Label("History", systemImage: "clock.arrow.circlepath")
            }
            .tag(AppTab.history)
        }
        .tint(BBColor.brand)
        .environment(router)
        .environment(container.purchaseManager)
        .task { await container.purchaseManager.start() }
        .onOpenURL { url in
            guard let deepLink = BeforeBuyDeepLink(url: url) else { return }
            router.open(deepLink)
        }
    }
}

#Preview {
    RootView(container: .preview())
}
