import SwiftUI

struct DrugRow: View {
    @Environment(DrugStore.self) private var store
    let drug: Drug

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(drug.en)
                    .font(Theme.title(15))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text("\(drug.ar) · \(drug.sci.isEmpty ? store.className(drug.classIndex) : drug.sci)")
                    .font(.caption)
                    .foregroundStyle(Theme.mute)
                    .lineLimit(1)
            }
            Spacer(minLength: 6)
            Text(verbatim: "\(formatPrice(drug.price)) EGP")
                .font(Theme.title(14))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Theme.bg, in: RoundedRectangle(cornerRadius: 10))
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
        .contentShape(Rectangle())
    }
}

struct DrugSheet: ViewModifier {
    @Binding var selected: Drug?
    func body(content: Content) -> some View {
        content.sheet(item: $selected) { d in
            NavigationStack {
                DetailView(drug: d)
                    .navigationDestination(for: Drug.self) { DetailView(drug: $0) }
            }
            .presentationDragIndicator(.visible)
        }
    }
}

extension View {
    func drugSheet(_ selected: Binding<Drug?>) -> some View { modifier(DrugSheet(selected: selected)) }
}

struct SectionTitle: View {
    let text: String
    init(_ t: String) { text = t }
    var body: some View {
        Text(text).font(.system(size: 18, weight: .bold))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 18)
    }
}

struct ClassTile: View {
    @Environment(DrugStore.self) private var store
    let index: Int
    let position: Int
    var body: some View {
        Button {
            store.activeClass = index
            store.tab = .home
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(store.className(index))
                    .font(Theme.title(13)).foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading).lineLimit(3)
                Spacer(minLength: 0)
                Text("\(store.classCounts[index] ?? 0) دواء")
                    .font(.caption).foregroundStyle(Theme.mute)
            }
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .topLeading)
            .padding(14)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay(alignment: .top) {
                Theme.accents[position % 4].frame(height: 4).clipShape(Capsule()).padding(.horizontal, 12)
            }
        }
        .buttonStyle(.plain)
    }
}
