import SwiftUI

extension Color {
    static let ejLightGreen = Color(hex: "D5F147")
    static let ejDarkerGreen = Color(hex: "034836")
    static let ejLimeGreen = Color(hex: "C8E836")
    
    // MARK: - Semantic Adaptive Colors
    
    /// Main background: White (Light) / Black (Dark)
    static var ejBackground: Color {
        Color(UIColor { trait in
            return trait.userInterfaceStyle == .dark ? .black : .white
        })
    }
    
    /// Secondary background: Off-White (Light) / Dark Gray (Dark)
    static var ejSecondaryBackground: Color {
        Color(UIColor { trait in
            return trait.userInterfaceStyle == .dark ? UIColor(white: 0.1, alpha: 1.0) : UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1.0)
        })
    }
    
    /// Card background: White (Light) / Dark Gray (Dark)
    static var ejCardBackground: Color {
        Color(UIColor { trait in
            return trait.userInterfaceStyle == .dark ? UIColor(white: 0.15, alpha: 1.0) : .white
        })
    }
    
    /// Primary Text: Dark Green (Light) / White (Dark)
    static var ejTextPrimary: Color {
        Color(UIColor { trait in
            return trait.userInterfaceStyle == .dark ? .white : UIColor(named: "ejDarkerGreen") ?? UIColor(red: 3/255, green: 72/255, blue: 54/255, alpha: 1.0)
        })
    }
    
    /// Secondary Text: Gray (Light) / Light Gray (Dark)
    static var ejTextSecondary: Color {
        Color(UIColor { trait in
            return trait.userInterfaceStyle == .dark ? UIColor.lightGray : UIColor.gray
        })
    }
    
    /// Accent Color: Dark Green (Light) / Lime Green (Dark)
    /// Used for icons or highlights that need to pop against the background
    static var ejAccent: Color {
        Color(UIColor { trait in
            return trait.userInterfaceStyle == .dark ? UIColor(red: 200/255, green: 232/255, blue: 54/255, alpha: 1.0) : UIColor(red: 3/255, green: 72/255, blue: 54/255, alpha: 1.0)
        })
    }
    
    // Semantic aliases
    static let primaryAction = ejLightGreen
    static let primaryBackground = ejDarkerGreen
}
