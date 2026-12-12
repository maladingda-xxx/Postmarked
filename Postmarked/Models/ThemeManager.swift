import SwiftUI
import Combine

enum AppTheme: String, CaseIterable {
    case morning = "Default"
    case archive = "Vintage"
    case night = "Dark"

    var name: LocalizedStringKey {
        switch self {
        case .morning: "Morning Stationery"
        case .archive: "Postmark Archive"
        case .night: "Midnight Letters"
        }
    }

    var colorScheme: ColorScheme { self == .night ? .dark : .light }
    var typeDesign: Font.Design { self == .archive ? .serif : .default }

    var sealSymbol: String {
        switch self {
        case .morning: "sun.horizon"
        case .archive: "paperplane"
        case .night: "moon.stars"
        }
    }

    var palette: ThemePalette {
        switch self {
        case .morning:
            ThemePalette(
                background: 0xF4F7F6, paper: 0xFFFFFF, ink: 0x192C39, secondaryInk: 0x48606C,
                line: 0xCBD6D9, accent: 0x234E68, envelope: 0xDCE9EB, fold: 0xC0D5D9
            )
        case .archive:
            ThemePalette(
                background: 0xECE8DB, paper: 0xFAF6EA, ink: 0x322A24, secondaryInk: 0x60544B,
                line: 0xC7BCAB, accent: 0x822D3B, envelope: 0xE7D7BA, fold: 0xD4BF9D
            )
        case .night:
            ThemePalette(
                background: 0x151D2E, paper: 0x202B41, ink: 0xEEF0F4, secondaryInk: 0xB2C0D8,
                line: 0x414E65, accent: 0xEDCE84, envelope: 0x2C3B56, fold: 0x435474,
                onAccent: 0x212B3F
            )
        }
    }
}

struct ThemePalette {
    let background: Color
    let paper: Color
    let ink: Color
    let secondaryInk: Color
    let line: Color
    let accent: Color
    let envelope: Color
    let fold: Color
    let onAccent: Color

    init(
        background: UInt32, paper: UInt32, ink: UInt32, secondaryInk: UInt32,
        line: UInt32, accent: UInt32, envelope: UInt32, fold: UInt32, onAccent: UInt32 = 0xFFFFFF
    ) {
        self.background = Color(rgb: background)
        self.paper = Color(rgb: paper)
        self.ink = Color(rgb: ink)
        self.secondaryInk = Color(rgb: secondaryInk)
        self.line = Color(rgb: line)
        self.accent = Color(rgb: accent)
        self.envelope = Color(rgb: envelope)
        self.fold = Color(rgb: fold)
        self.onAccent = Color(rgb: onAccent)
    }
}

private extension Color {
    init(rgb: UInt32) {
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

final class ThemeManager: ObservableObject {
    @Published private(set) var current: AppTheme

    private let storageKey = "appTheme"

    init() {
        let stored = UserDefaults.standard.string(forKey: storageKey)
        current = stored.flatMap(AppTheme.init(rawValue:)) ?? .morning
    }

    func set(_ theme: AppTheme) {
        UserDefaults.standard.set(theme.rawValue, forKey: storageKey)
        current = theme
    }

    var palette: ThemePalette { current.palette }
    var backgroundColor: Color { palette.background }
    var cardBackground: Color { palette.paper }
    var primaryText: Color { palette.ink }
    var secondaryText: Color { palette.secondaryInk }
    var accentColor: Color { palette.accent }
    var titleFont: Font { .system(.title2, design: current.typeDesign, weight: .semibold) }
    var bodyFont: Font { .system(.body, design: current.typeDesign) }
}
