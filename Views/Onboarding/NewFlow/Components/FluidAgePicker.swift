import SwiftUI

struct FluidAgePicker: View {
    @Binding var selection: Int
    let range: ClosedRange<Int>
    
    // Config
    private let itemHeight: CGFloat = 60
    private let visibleItems: Int = 5
    
    // State
    @State private var dragOffset: CGFloat = 0
    
    private var rangeArray: [Int] {
        Array(range)
    }
    
    var body: some View {
        GeometryReader { geometry in
            let midY = geometry.size.height / 2
            
            ZStack {
                // Background tappable area
                Color.black.opacity(0.001)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                dragOffset = value.translation.height
                            }
                            .onEnded { value in
                                let predictedEndOffset = value.translation.height + (value.velocity.height * 0.2)
                                let itemsScrolled = round(predictedEndOffset / itemHeight)
                                let currentEffectiveIndex = CGFloat(selection - range.lowerBound)
                                let newIndex = currentEffectiveIndex - itemsScrolled
                                
                                let clampedIndex = min(max(newIndex, 0), CGFloat(range.count - 1))
                                let newSelection = range.lowerBound + Int(clampedIndex)
                                
                                if newSelection != selection {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        selection = newSelection
                                        dragOffset = 0
                                    }
                                } else {
                                     withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        dragOffset = 0
                                    }
                                }
                            }
                    )
                
                // Items
                ForEach(rangeArray, id: \.self) { age in
                    let index = CGFloat(age - range.lowerBound)
                    let selectedIndex = CGFloat(selection - range.lowerBound)
                    
                    // Calculate visual offset
                    // We want the selected item at 0 (center)
                    // Visual Offset = (index - selectedIndex) * itemHeight + dragOffset
                    let visualOffset = (index - selectedIndex) * itemHeight + dragOffset
                    
                    // Simple cull to improve performance
                    if abs(visualOffset) < (geometry.size.height / 2 + itemHeight) {
                        let distanceFromCenter = abs(visualOffset)
                        let maxDistance = itemHeight * 2.5
                        
                        // Scaling logic
                        let scale = max(0.6, 1.0 - (distanceFromCenter / maxDistance))
                        let opacity = max(0.3, 1.0 - (distanceFromCenter / maxDistance))
                        
                        Text("\(age)")
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(.ejDarkerGreen)
                            .scaleEffect(scale)
                            .opacity(opacity)
                            .position(x: geometry.size.width / 2, y: midY + visualOffset)
                    }
                }
            }
            .clipped()
        }
    }
}

#if os(iOS)
@available(iOS 17.0, *)
extension FluidAgePicker {
    // Helper to ensure scroll position binding works smoothly if needed
    // In iOS 17+, .scrollPosition(id:) with .scrollTargetBehavior is powerful.
}
#endif
