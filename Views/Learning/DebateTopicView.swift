import SwiftUI

struct DebateTopicView: View {
    let onBack: () -> Void
    let onStartDebate: (String) -> Void
    
    @State private var currentTopic: String = "Is social media good for society?"
    @State private var isAnimating = false
    
    let topics = [
        "Is AI dangerous for humanity?",
        "Should homework be banned?",
        "Is colonization of Mars a good idea?",
        "Do video games cause violence?",
        "Should public transport be free?",
        "Is remote work better than office work?",
        "Should plastic bags be completely banned?",
        "Is privacy dead in the digital age?",
        "Should college education be free?",
        "Are electric cars really better for the environment?"
    ]
    
    var body: some View {
        ZStack {
            // Background
            Color.ejBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    EJButton(icon: "arrow.left", variant: .back, action: onBack)
                    
                    Spacer()
                    
                    Text("DEBATE ARENA")
                        .font(DesignSystem.font(.headline))
                        .kerning(2)
                        .foregroundColor(.ejTextPrimary)
                    
                    Spacer()
                    
                    // Spacer for balance
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                
                Spacer()
                
                // Main Card
                EJCard(padding: 24) {
                    VStack(spacing: 0) {
                        VStack(spacing: 24) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 40))
                                .foregroundColor(.ejAccent)
                            
                            Text("YOUR TOPIC")
                                .font(DesignSystem.font(.caption))
                                .fontWeight(.bold)
                                .kerning(1.5)
                                .foregroundColor(.ejTextSecondary)
                            
                            Text(currentTopic)
                                .font(DesignSystem.font(.largeTitle))
                                .multilineTextAlignment(.center)
                                .foregroundColor(.ejTextPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 140) // Fixed height
                                .id(currentTopic)
                                .transition(.opacity.combined(with: .scale))
                        }
                        .padding(40)
                        
                        // Separator
                        Rectangle()
                            .fill(Color.clear)
                            .frame(height: 30)
                        
                        // Shuffle Button
                        EJButton("NEW TOPIC", variant: .secondary, action: nextTopic)
                            .padding(.bottom, 24)
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Action Area
                VStack(spacing: 20) {
                    Text("Ready to argue your point?")
                        .font(DesignSystem.font(.body))
                        .foregroundColor(.ejTextSecondary)
                    
                    EJButton("FIND OPPONENT", variant: .primary) {
                        onStartDebate(currentTopic)
                    }
                }
                .padding(30)
                // No special background needed if we want clean look, or use card background rectangular
            }
        }
    }
    
    private func nextTopic() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            currentTopic = topics.randomElement() ?? currentTopic
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
