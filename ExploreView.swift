import SwiftUI

struct ExploreView: View {
    @Environment(DrugStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    Logo()
                    SectionTitle("استكشاف التصنيفات")
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 8) {
                        ForEach(Array(store.topClasses.enumerated()), id: \.element) { pos, idx in
                            ClassTile(index: idx, position: pos)
                        }
                    }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Theme.bg)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct SavedView: View {
    @Environment(DrugStore.self) private var store
    @State private var selected: Drug?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 8) {
                    Logo()
                    SectionTitle("الأدوية المحفوظة")
                    let list = store.savedDrugs()
                    if list.isEmpty {
                        Text("لم تحفظ شيئًا بعد. افتح أي دواء واضغط على القلب.")
                            .foregroundStyle(Theme.mute).multilineTextAlignment(.center).padding(.top, 40)
                    }
                    ForEach(list) { d in
                        Button { selected = d } label: { DrugRow(drug: d) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Theme.bg)
            .toolbar(.hidden, for: .navigationBar)
            .drugSheet($selected)
        }
    }
}
