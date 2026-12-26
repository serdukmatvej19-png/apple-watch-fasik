import SwiftUI

enum FaceitTheme {
    // Deep OLED black & dark charcoal surfaces
    static let background = Color(red: 0.04, green: 0.04, blue: 0.05)
    static let surface = Color(red: 0.10, green: 0.10, blue: 0.12)
    static let surfaceElevated = Color(red: 0.14, green: 0.14, blue: 0.17)
    static let border = Color.white.opacity(0.08)

    // Signature FACEIT red & fiery orange-red accents
    static let accentRed = Color(red: 0.96, green: 0.21, blue: 0.18)
    static let accentCrimson = Color(red: 0.80, green: 0.08, blue: 0.14)
    static let accentOrange = Color(red: 1.00, green: 0.33, blue: 0.00)

    // Semantic statuses
    static let winGreen = Color(red: 0.18, green: 0.82, blue: 0.44)
    static let lossRed = Color(red: 0.95, green: 0.24, blue: 0.24)
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.66)
    static let textTertiary = Color(white: 0.44)

    static let heroGradient = LinearGradient(
        colors: [accentRed, accentOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [surfaceElevated, surface],
        startPoint: .top,
        endPoint: .bottom
    )

    /// FACEIT skill level color (1 to 10)
    static func levelColor(for level: Int) -> Color {
        switch level {
        case 1:
            return Color(white: 0.78)
        case 2, 3:
            return Color(red: 0.18, green: 0.82, blue: 0.36)
        case 4, 5, 6, 7:
            return Color(red: 0.99, green: 0.78, blue: 0.12)
        case 8, 9:
            return Color(red: 1.00, green: 0.42, blue: 0.06)
        case 10:
            return accentRed
        default:
            return textSecondary
        }
    }
}

struct FaceitCardModifier: ViewModifier {
    var accentBorder: Bool = false
    var cornerRadius: CGFloat = 14
    var padding: CGFloat = 10

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(FaceitTheme.cardGradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        accentBorder ? FaceitTheme.accentRed.opacity(0.45) : FaceitTheme.border,
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func faceitCard(accentBorder: Bool = false, cornerRadius: CGFloat = 14, padding: CGFloat = 10) -> some View {
        modifier(FaceitCardModifier(accentBorder: accentBorder, cornerRadius: cornerRadius, padding: padding))
    }

    @ViewBuilder
    func adaptiveWatchTabStyle() -> some View {
        #if os(watchOS)
        if #available(watchOS 10.0, *) {
            self.tabViewStyle(.verticalPage)
        } else {
            self.tabViewStyle(.page)
        }
        #else
        self
        #endif
    }
}

struct FaceitLevelBadge: View {
    let level: Int
    var size: CGFloat = 30

    var body: some View {
        let clamped = max(1, min(10, level))
        let color = FaceitTheme.levelColor(for: clamped)

        ZStack {
            Circle()
                .fill(Color.black.opacity(0.75))
            Circle()
                .trim(from: 0.12, to: 0.88)
                .stroke(color.opacity(0.28), style: StrokeStyle(lineWidth: max(2.5, size * 0.11), lineCap: .round))
                .rotationEffect(.degrees(90))
            Circle()
                .trim(from: 0.12, to: 0.12 + 0.76 * (Double(clamped) / 10.0))
                .stroke(color, style: StrokeStyle(lineWidth: max(2.5, size * 0.11), lineCap: .round))
                .rotationEffect(.degrees(90))

            Text("\(clamped)")
                .font(.system(size: size * 0.44, weight: .heavy, design: .rounded))
                .foregroundColor(color)
        }
        .frame(width: size, height: size)
    }
}
