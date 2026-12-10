import SwiftUI

struct DetailView: View {
    @Environment(DrugStore.self) private var store
    let drug: Drug

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text(drug.en).font(Theme.title(24)).foregroundStyle(Theme.ink)
                Text(drug.ar).font(.system(size: 16)).foregroundStyle(Theme.mute)

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(verbatim: formatPrice(drug.price)).font(Theme.heavy(46))
                    Text("جنيه مصري").font(.subheadline).foregroundStyle(Theme.mute)
                }
                .environment(\.layoutDirection, .leftToRight)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 14)

                CapsuleBar().padding(.vertical, 12)

                info("المادة الفعالة", drug.sci.isEmpty ? "غير متوفرة" : drug.sci)
                info("الشركة", drug.manufacturer.isEmpty ? "غير متوفرة" : drug.manufacturer)
                info("التصنيف", store.className(drug.classIndex))
                info("الاستخدام", routeLabels[drug.route] ?? drug.route)

                let alts = store.alternatives(for: drug)
                if !alts.isEmpty {
                    SectionTitle("بدائل بنفس المادة الفعالة")
                    ForEach(alts) { a in
                        NavigationLink(value: a) { altRow(a) }.buttonStyle(.plain)
                    }
                }

                Text("الأسعار حسب البيانات المرفقة وقد تتغير. استشر الصيدلي أو الطبيب قبل استبدال أي دواء.")
                    .font(.caption).foregroundStyle(Theme.mute).padding(.top, 18)
            }
            .padding(.horizontal, 18).padding(.bottom, 28)
        }
        .background(Theme.bg)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { store.toggleSaved(drug) } label: {
                    Image(systemName: store.isSaved(drug) ? "heart.fill" : "heart").foregroundStyle(Theme.coral)
                }
                .accessibilityLabel("حفظ")
            }
        }
    }

    private func info(_ k: String, _ v: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(k).foregroundStyle(Theme.mute)
            Spacer(minLength: 8)
            Text(v).fontWeight(.medium).foregroundStyle(Theme.ink).multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 4)
    }

    private func altRow(_ a: Drug) -> some View {
        let diff = drug.price - a.price
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(a.en).font(Theme.title(14)).foregroundStyle(Theme.ink).lineLimit(1)
                Text(a.manufacturer).font(.caption).foregroundStyle(Theme.mute).lineLimit(1)
            }
            Spacer(minLength: 6)
            if diff > 0 {
                Text(verbatim: "وفّر \(formatPrice(diff))")
                    .font(.system(size: 12, weight: .bold)).foregroundStyle(Theme.good)
            }
            Text(verbatim: formatPrice(a.price))
                .font(Theme.title(14)).foregroundStyle(Theme.ink)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Theme.bg, in: RoundedRectangle(cornerRadius: 10))
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
    }
}
