import SwiftUI

private struct SearchKey: Hashable {
    var q: String
    var route: String?
    var cls: Int?
    var loaded: Int
}

struct HomeView: View {
    @Environment(DrugStore.self) private var store
    @State private var query = ""
    @State private var route: String? = nil
    @State private var results: [Drug] = []
    @State private var limit = 40
    @State private var selected: Drug?

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespaces).isEmpty || route != nil || store.activeClass != nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 8) {
                    Logo()
                    Text("دليل الأدوية المصرية · \(store.drugs.count) دواء")
                        .font(.subheadline).foregroundStyle(Theme.mute)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 8)
                    searchField
                    chips
                    if store.isLoading {
                        ProgressView().padding(.top, 40)
                    } else if isSearching {
                        resultsList
                    } else {
                        discover
                    }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.bg)
            .toolbar(.hidden, for: .navigationBar)
            .drugSheet($selected)
            .task(id: SearchKey(q: query, route: route, cls: store.activeClass, loaded: store.drugs.count)) {
                try? await Task.sleep(for: .milliseconds(120))
                if Task.isCancelled { return }
                results = isSearching ? store.search(query, route: route, cls: store.activeClass) : []
                limit = 40
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Theme.mute)
            TextField("اسم الدواء أو المادة الفعالة", text: $query)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.mute) }
            }
        }
        .padding(.horizontal, 14).frame(height: 52)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.ink, lineWidth: 1.5))
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(routeChips, id: \.self) { k in
                    chip(routeLabels[k] ?? k, on: route == k) { route = (route == k) ? nil : k }
                }
                if let c = store.activeClass {
                    chip("\(store.className(c)) ✕", on: true) { store.activeClass = nil }
                }
            }
            .padding(.vertical, 8)
        }
    }

    private func chip(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 13))
                .padding(.horizontal, 13).padding(.vertical, 7)
                .foregroundStyle(on ? Theme.bg : Theme.ink)
                .background(on ? Theme.ink : Theme.card, in: Capsule())
                .overlay(Capsule().stroke(Theme.ink.opacity(0.12)))
        }
    }

    private var resultsList: some View {
        Group {
            Text("\(results.count) نتيجة").font(.footnote).foregroundStyle(Theme.mute)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 6)
            if results.isEmpty {
                Text("لا توجد نتائج. جرّب الاسم العلمي أو كتابة أقل.")
                    .foregroundStyle(Theme.mute).padding(.top, 40)
            }
            ForEach(results.prefix(limit)) { d in
                Button { selected = d } label: { DrugRow(drug: d) }.buttonStyle(.plain)
            }
            if results.count > limit {
                Button("عرض المزيد") { limit += 40 }
                    .padding(.horizontal, 22).padding(.vertical, 10)
                    .background(Theme.ink, in: Capsule()).foregroundStyle(Theme.bg)
                    .padding(.top, 8)
            }
        }
    }

    private var discover: some View {
        Group {
            if let x = store.dayPick {
                SectionTitle("دواء اليوم")
                Button { selected = x } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(x.manufacturer).font(.caption).opacity(0.7)
                        Text(x.en).font(Theme.title(22)).multilineTextAlignment(.leading)
                        Text(x.ar).font(.subheadline).opacity(0.7)
                        Text(verbatim: "\(formatPrice(x.price)) EGP")
                            .font(Theme.heavy(32)).padding(.top, 10)
                    }
                    .foregroundStyle(Theme.bg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(alignment: .topTrailing) {
                        Circle().fill(Theme.coral).frame(width: 90, height: 90).offset(x: 18, y: -18)
                    }
                    .background(Theme.ink, in: RoundedRectangle(cornerRadius: 24))
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }
                .buttonStyle(.plain)
            }
            SectionTitle("تصفح حسب التصنيف")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible())], spacing: 8) {
                ForEach(Array(store.topClasses.prefix(6).enumerated()), id: \.element) { pos, idx in
                    ClassTile(index: idx, position: pos)
                }
            }
        }
    }
}
