import SwiftUI

enum Pulse {
    static let unit: CGFloat = 8
    static let inset: CGFloat = 16
    static let section: CGFloat = 24
    static let radius: CGFloat = 16
    static let balance = Font.largeTitle.bold()
    static let heading = Font.title3.bold()
    static let caption = Font.subheadline

    static let background = adaptive(0xF2F4FA, 0x0F172A)
    static let surface = adaptive(0xFFFFFF, 0x1E293B)
    static let accent = adaptive(0x6736CF, 0xAB91FF)
    static let violet = Color(red: 139/255, green: 92/255, blue: 246/255)
    static let income = adaptive(0x007451, 0x34D399)
    static let expense = adaptive(0xBC284E, 0xFB7185)
    static let muted = adaptive(0x526078, 0xAAB9CD)

    private static func adaptive(_ light: Int, _ dark: Int) -> Color {
        Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(rgb >> 16) / 255,
                           green: CGFloat((rgb >> 8) & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        })
    }
}

struct PulseCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Pulse.inset) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Pulse.inset)
        .background(Pulse.surface, in: RoundedRectangle(cornerRadius: Pulse.radius))
    }
}

struct PulseButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color(red: 0.39, green: 0.20, blue: 0.79), in: Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
