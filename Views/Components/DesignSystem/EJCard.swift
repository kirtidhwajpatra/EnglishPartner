import SwiftUI

struct EJCard<Content: View>: View {
    let padding: CGFloat
    let content: Content
    
    init(padding: CGFloat = DesignSystem.Padding.card, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(Color.ejCardBackground)
            .clipShape(Rectangle()) // Sharp aesthetic
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}
