import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

enum Theme {
    static let bg = Color(light: 0xEEF2EE, dark: 0x0C1614)
    static let card = Color(light: 0xFFFFFF, dark: 0x15221F)
    static let ink = Color(light: 0x0F2420, dark: 0xE8F0EC)
    static let mute = Color(light: 0x5E7069, dark: 0x8FA39B)
    static let coral = Color(light: 0xFF5B45, dark: 0xFF5B45)
    static let cobalt = Color(light: 0x2F45FF, dark: 0x7C8BFF)
    static let good = Color(light: 0x0E8A5F, dark: 0x3DDC97)
    static let accents: [Color] = [coral, cobalt, good, ink]

    static func title(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func heavy(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
}

func formatPrice(_ p: Double) -> String {
    p.formatted(.number.locale(Locale(identifier: "en_US")).precision(.fractionLength(0...2)))
}

/// الشعار: كلمة DRUG وبعدها كبسولة بدل حرف I
struct PillMark: View {
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Theme.coral)
            Rectangle().fill(Theme.card)
        }
        .frame(width: 14, height: 42)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Theme.ink, lineWidth: 2))
        .rotationEffect(.degrees(14))
    }
}

struct Logo: View {
    var body: some View {
        HStack(spacing: 8) {
            Text("DRUG")
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .tracking(-1.5)
                .foregroundStyle(Theme.ink)
            PillMark()
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CapsuleBar: View {
    var body: some View {
        LinearGradient(stops: [
            .init(color: Theme.coral, location: 0), .init(color: Theme.coral, location: 0.5),
            .init(color: Theme.cobalt, location: 0.5), .init(color: Theme.cobalt, location: 1)
        ], startPoint: .leading, endPoint: .trailing)
        .frame(height: 12)
        .clipShape(Capsule())
    }
}
