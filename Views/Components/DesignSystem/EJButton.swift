import SwiftUI

struct EJButton: View {
    enum Variant {
        case primary
        case secondary
        case glass(shape: AnyShape = AnyShape(Rectangle()))
        case back // Specialized Glass Back Button
    }
    
    let title: String?
    let icon: String?
    let variant: Variant
    let action: () -> Void
    
    // Initializers for convenience
    init(_ title: String, variant: Variant = .primary, action: @escaping () -> Void) {
        self.title = title
        self.icon = nil
        self.variant = variant
        self.action = action
    }
    
    init(icon: String, variant: Variant = .glass(shape: AnyShape(Circle())), action: @escaping () -> Void) {
        self.title = nil
        self.icon = icon
        self.variant = variant
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            content
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch variant {
        case .primary:
            HStack {
                if let title = title { Text(title) }
                if let icon = icon { Image(systemName: icon) }
            }
            .font(DesignSystem.font(.button))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.ejDarkerGreen)
            .clipShape(Rectangle()) // Sharp
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            
        case .secondary:
            HStack {
                if let title = title { Text(title) }
            }
            .font(DesignSystem.font(.button))
            .foregroundColor(.ejDarkerGreen)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.ejLightGreen.opacity(0.2))
            .clipShape(Rectangle())
            
        case .glass(let shape):
            HStack {
                if let title = title {
                    Text(title)
                        .font(DesignSystem.font(.button))
                        .kerning(1)
                }
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
            }
            .foregroundColor(.ejTextPrimary)
            .padding(title != nil ? .vertical : .all, title != nil ? 8 : 12)
            .padding(.horizontal, title != nil ? 16 : 0)
            .background(.ultraThinMaterial)
            .clipShape(shape)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
            .overlay(
                shape
                    .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
            )
            
        case .back:
            Image(systemName: "arrow.left")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.ejTextPrimary)
                .padding(12)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                )
        }
    }
}
