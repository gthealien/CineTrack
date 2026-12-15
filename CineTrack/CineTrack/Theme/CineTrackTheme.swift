import SwiftUI

enum CineTrackTheme {

    static let purple = Color(
        red: 117.0 / 255,
        green: 66.0 / 255,
        blue: 184.0 / 255
    )

    static let green = Color(
        red: 168.0 / 255,
        green: 230.0 / 255,
        blue: 61.0 / 255
    )

    static let background = Color(
        red: 20.0 / 255,
        green: 16.0 / 255,
        blue: 29.0 / 255
    )

    static let cardBackground = Color(
        red: 37.0 / 255,
        green: 28.0 / 255,
        blue: 53.0 / 255
    )

    static let lightPurple = Color(
        red: 185.0 / 255,
        green: 154.0 / 255,
        blue: 239.0 / 255
    )

    static let textPrimary = Color.white

    static let textSecondary = Color.white.opacity(0.65)

    static let gradient = LinearGradient(
        colors: [purple, background],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
