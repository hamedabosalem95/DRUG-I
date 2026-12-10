# DRUG I — دليل الأدوية المصرية (SwiftUI)

المتطلبات: Xcode 15 أو أحدث (أو تطبيق Swift Playgrounds 4.4+)، وiOS 17+.

## التشغيل
1. فك الضغط ثم افتح المجلد `DRUG I.swiftpm` بـ Xcode (أو Swift Playgrounds).
2. اختر جهاز iPhone أو محاكيًا ثم Run.
3. غيّر `bundleIdentifier` و`teamIdentifier` في `Package.swift` عند التشغيل على جهاز حقيقي.

## بديل: مشروع Xcode عادي
1. File ▸ New ▸ Project ▸ iOS App (SwiftUI)، وحدد الحد الأدنى iOS 17.
2. احذف ملفي `ContentView.swift` و`...App.swift` الافتراضيين.
3. اسحب كل ملفات `.swift` (بدون `Package.swift`) مع `drugs.json` إلى المشروع، وفعّل Copy items وأضفها للـ Target.

## الهيكل
- `Models.swift`: النماذج والبحث والبدائل والحفظ
- `Theme.swift`: الألوان والشعار (الكبسولة)
- `HomeView / DetailView / ExploreView`: الشاشات
- `drugs.json`: البيانات (25,070 دواء)
