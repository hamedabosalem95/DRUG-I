import SwiftUI

@main
struct DrugIApp: App {
    @State private var store = DrugStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .environment(\.layoutDirection, .rightToLeft)
                .task { await store.load() }
        }
    }
}

struct ContentView: View {
    @Environment(DrugStore.self) private var store

    var body: some View {
        TabView(selection: Bindable(store).tab) {
            HomeView()
                .tabItem { Label("بحث", systemImage: "magnifyingglass") }
                .tag(AppTab.home)
            ExploreView()
                .tabItem { Label("استكشاف", systemImage: "square.grid.2x2") }
                .tag(AppTab.explore)
            SavedView()
                .tabItem { Label("المحفوظة", systemImage: "heart") }
                .tag(AppTab.saved)
        }
        .tint(Theme.coral)
    }
}
