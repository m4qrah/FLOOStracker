import SwiftUI

enum DS {

    // MARK: - Colors
    enum Color {
        static let bg       = SwiftUI.Color(.systemGroupedBackground)
        static let card     = SwiftUI.Color(.secondarySystemGroupedBackground)
        static let ink      = SwiftUI.Color.primary
        static let inkLight = SwiftUI.Color.secondary
        static let gold     = SwiftUI.Color(red: 0.82, green: 0.67, blue: 0.37)
    }

    // MARK: - Corner radius
    enum Radius {
        static let card: CGFloat = 16
        static let chip: CGFloat = 20
        static let icon: CGFloat = 10
    }

    // MARK: - Spacing
    enum Space {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }
}
