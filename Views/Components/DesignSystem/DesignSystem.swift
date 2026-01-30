import SwiftUI

/// Centralized Design System Configuration
struct DesignSystem {
    
    // MARK: - Typography
    enum FontStyle {
        case largeTitle
        case title
        case headline
        case body
        case button
        case caption
        
        var size: CGFloat {
            switch self {
            case .largeTitle: return 32
            case .title: return 20
            case .headline: return 16
            case .body: return 14
            case .button: return 16
            case .caption: return 12
            }
        }
        
        var weight: Font.Weight {
            switch self {
            case .largeTitle, .title, .button: return .bold
            case .headline: return .semibold
            case .body, .caption: return .medium
            }
        }
    }
    
    static func font(_ style: FontStyle) -> Font {
        return .system(size: style.size, weight: style.weight, design: .default)
    }
    
    // MARK: - Layout
    struct Padding {
        static let standard: CGFloat = 24
        static let vertical: CGFloat = 20
        static let card: CGFloat = 24
        static let small: CGFloat = 12
    }
    
    struct CornerRadius {
        static let card: CGFloat = 0 // Sharp aesthetic
        static let button: CGFloat = 0 // Sharp aesthetic, unless overridden (e.g. Back button)
        static let circle: CGFloat = 999
    }
}
