import Foundation
import Observation

enum AppTab: Hashable { case home, explore, saved }

let routeLabels: [String: String] = [
    "ORAL.SOLID": "أقراص وكبسولات", "ORAL.LIQUID": "شراب", "TOPICAL": "موضعي",
    "INJECTION": "حقن", "EFF": "فوار", "SPRAY": "بخاخ", "EYE": "للعين",
    "VAGINAL": "مهبلي", "MOUTH": "للفم", "RECTAL": "تحاميل", "SOAP": "صابون",
    "EAR": "للأذن", "UNKNOWN": "غير محدد"
]
let routeChips = ["ORAL.SOLID", "ORAL.LIQUID", "TOPICAL", "INJECTION", "EYE", "SPRAY"]

extension String {
    /// توحيد الحروف العربية لتحسين البحث
    var norm: String {
        var s = lowercased()
        for (a, b) in [("أ", "ا"), ("إ", "ا"), ("آ", "ا"), ("ة", "ه"), ("ى", "ي")] {
            s = s.replacingOccurrences(of: a, with: b)
        }
        return s
    }
}

struct Drug: Identifiable, Hashable, Sendable {
    let id: Int
    let en: String
    let ar: String
    let sci: String
    let manufacturer: String
    let classIndex: Int
    let route: String
    let price: Double
    let enKey: String
    let searchKey: String
    let sciKey: String

    static func == (l: Drug, r: Drug) -> Bool { l.id == r.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}

struct ParsedData: Sendable {
    let drugs: [Drug]
    let classes: [String]
}

@MainActor @Observable
final class DrugStore {
    var drugs: [Drug] = []
    var classes: [String] = []
    var isLoading = true
    var tab: AppTab = .home
    var activeClass: Int? = nil
    private(set) var saved: Set<Int> = []
    private(set) var topClasses: [Int] = []
    private(set) var classCounts: [Int: Int] = [:]
    private(set) var dayPick: Drug?
    @ObservationIgnored private var bySci: [String: [Int]] = [:]
    @ObservationIgnored private let savedKey = "drugi.saved"

    init() {
        saved = Set((UserDefaults.standard.array(forKey: savedKey) as? [Int]) ?? [])
    }

    func load() async {
        guard drugs.isEmpty else { return }
        let parsed = await Task.detached(priority: .userInitiated) { DrugStore.parse() }.value
        drugs = parsed.drugs
        classes = parsed.classes
        var counts: [Int: Int] = [:]
        var index: [String: [Int]] = [:]
        for d in parsed.drugs {
            counts[d.classIndex, default: 0] += 1
            if !d.sciKey.isEmpty { index[d.sciKey, default: []].append(d.id) }
        }
        classCounts = counts
        bySci = index
        topClasses = counts
            .filter { !classes[$0.key].isEmpty && classes[$0.key] != "." }
            .sorted { $0.value > $1.value }
            .prefix(12).map { $0.key }
        dayPick = drugs.randomElement()
        isLoading = false
    }

    nonisolated static func parse() -> ParsedData {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle.main
        #endif
        guard let url = bundle.url(forResource: "drugs", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let ms = obj["m"] as? [String], let cs = obj["c"] as? [String],
              let rs = obj["r"] as? [String], let ds = obj["d"] as? [[Any]]
        else { return ParsedData(drugs: [], classes: []) }

        var out: [Drug] = []
        out.reserveCapacity(ds.count)
        for (i, r) in ds.enumerated() where r.count >= 7 {
            let en = r[0] as? String ?? ""
            let ar = r[1] as? String ?? ""
            let sci = r[2] as? String ?? ""
            let m = (r[3] as? NSNumber)?.intValue ?? 0
            let c = (r[4] as? NSNumber)?.intValue ?? 0
            let ro = (r[5] as? NSNumber)?.intValue ?? 0
            let p = (r[6] as? NSNumber)?.doubleValue ?? 0
            out.append(Drug(
                id: i, en: en, ar: ar, sci: sci,
                manufacturer: ms.indices.contains(m) ? ms[m] : "",
                classIndex: c,
                route: rs.indices.contains(ro) ? rs[ro] : "UNKNOWN",
                price: p,
                enKey: en.norm,
                searchKey: "\(en) \(ar) \(sci)".norm,
                sciKey: sci.uppercased().filter { !$0.isWhitespace }
            ))
        }
        return ParsedData(drugs: out, classes: cs)
    }

    func className(_ i: Int) -> String {
        classes.indices.contains(i) ? classes[i].replacingOccurrences(of: ".", with: " › ") : ""
    }

    func isSaved(_ d: Drug) -> Bool { saved.contains(d.id) }

    func toggleSaved(_ d: Drug) {
        if saved.contains(d.id) { saved.remove(d.id) } else { saved.insert(d.id) }
        UserDefaults.standard.set(Array(saved), forKey: savedKey)
    }

    func savedDrugs() -> [Drug] { saved.sorted().compactMap { drugs.indices.contains($0) ? drugs[$0] : nil } }

    func search(_ query: String, route: String?, cls: Int?) -> [Drug] {
        let tokens = query.norm.split(separator: " ").map(String.init)
        var out = drugs.filter { d in
            (route == nil || d.route == route!) &&
            (cls == nil || d.classIndex == cls!) &&
            tokens.allSatisfy { d.searchKey.contains($0) }
        }
        if let first = tokens.first {
            out.sort {
                let a = $0.enKey.hasPrefix(first) ? 0 : 1
                let b = $1.enKey.hasPrefix(first) ? 0 : 1
                return a != b ? a < b : $0.price < $1.price
            }
        }
        return out
    }

    /// بدائل بنفس المادة الفعالة ونفس طريقة الاستخدام، من الأرخص
    func alternatives(for d: Drug) -> [Drug] {
        guard !d.sciKey.isEmpty, let ids = bySci[d.sciKey] else { return [] }
        return ids.filter { $0 != d.id && drugs[$0].route == d.route }
            .map { drugs[$0] }
            .sorted { $0.price < $1.price }
            .prefix(25).map { $0 }
    }
}
