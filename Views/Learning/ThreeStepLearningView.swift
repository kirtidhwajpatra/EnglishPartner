
import SwiftUI

// MARK: - ThreeStepLearningView (Enhanced)
struct ThreeStepLearningView: View {
    @StateObject var viewModel: ThreeStepLearningViewModel
    @Environment(\.presentationMode) var presentationMode
    
    // Animation States
    @State private var isPulsing = false
    @State private var showHeader = false
    
    var body: some View {
        ZStack {
            // Background
            Color.ejBackground.ignoresSafeArea()
            
            if viewModel.currentStep == .success {
                SuccessView(word: viewModel.currentWord.text) {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    viewModel.finish()
                    presentationMode.wrappedValue.dismiss()
                }
                .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
            } else {
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.ejTextSecondary)
                                .padding(12)
                                .background(Color.ejCardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12)) // Sharper
                        }
                        Spacer()
                        Text("Learn & Speak")
                            .font(.system(size: 16, weight: .semibold)) // Standard
                            .foregroundColor(.ejTextSecondary)
                        Spacer()
                        Spacer().frame(width: 44) // Balance
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                    
                    // Main Word Card
                    VStack(spacing: 10) {
                        Text(viewModel.currentWord.text)
                            .font(.system(size: 36, weight: .bold)) // Standard
                            .foregroundColor(.ejTextPrimary) // Brand Green
                            .multilineTextAlignment(.center)
                    }
                    .padding(.bottom, 40)
                    
                    // Steps Container
                    VStack(spacing: 20) {
                        
                        // Step 1: Hear
                        HStack(spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8) // Sharp
                                    .fill(Color(hex: "BDE00E").opacity(0.3)) // Darker tint for contrast
                                    .frame(width: 50, height: 50)
                                Text("1")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(Color(hex: "06624A"))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Listen")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.ejTextPrimary) // High contrast
                                Text("Tap to hear pronunciation")
                                    .font(.system(size: 14))
                                    .foregroundColor(.ejTextSecondary)
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                viewModel.playTargetWord()
                            }) {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color(hex: "06624A"))
                                    .padding(12)
                                    .background(Color(hex: "BDE00E"))
                                    .clipShape(RoundedRectangle(cornerRadius: 8)) // Sharp
                                    .shadow(color: Color(hex: "BDE00E").opacity(0.4), radius: 4, x: 0, y: 2)
                            }
                        }
                        .padding(20)
                        .background(Color.ejCardBackground)
                        .cornerRadius(4) // Very sharp
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2) // Stronger shadow for contrast
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                        )
                        
                        // Step 2 & 3: Speak & Verify
                        VStack(spacing: 24) {
                            HStack(spacing: 16) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8) // Sharp
                                        .fill(Color(hex: "06624A").opacity(0.15)) // Better contrast
                                        .frame(width: 50, height: 50)
                                    Text("2")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color(hex: "06624A"))
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Speak")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.ejTextPrimary)
                                    Text("Tap mic and read aloud")
                                        .font(.system(size: 14))
                                        .foregroundColor(.ejTextSecondary)
                                }
                                Spacer()
                            }
                            
                            // Mic Interaction Area
                            ZStack {
                                // Pulsing Rings
                                if viewModel.matchStatus == .listening {
                                    Circle()
                                        .stroke(Color(hex: "06624A").opacity(0.2), lineWidth: 2)
                                        .frame(width: 140, height: 140)
                                        .scaleEffect(isPulsing ? 1.3 : 1.0)
                                        .opacity(isPulsing ? 0.0 : 1.0)
                                        .onAppear {
                                            withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                                                isPulsing = true
                                            }
                                        }
                                }
                                
                                Button(action: {
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    viewModel.startListening()
                                }) {
                                    ZStack {
                                        Circle() // Keep mic circular (convention) or make square? User said "cards", but mic button usually circular. Let's keep circle for button itself but sharp container.
                                            .fill(viewModel.matchStatus == .listening ? Color.red.opacity(0.1) : Color(hex: "06624A").opacity(0.05))
                                            .frame(width: 100, height: 100)
                                        
                                        Image(systemName: viewModel.matchStatus == .listening ? "mic.fill" : "mic")
                                            .font(.system(size: 40))
                                            .foregroundColor(viewModel.matchStatus == .listening ? .red : Color(hex: "06624A"))
                                            .scaleEffect(viewModel.matchStatus == .listening ? 1.1 : 1.0)
                                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: viewModel.matchStatus)
                                    }
                                }
                            }
                            .padding(.vertical, 10)
                            
                            // Feedback Text
                            if !viewModel.recognizedText.isEmpty {
                                Text("\"\(viewModel.recognizedText)\"")
                                    .font(.system(size: 24, weight: .medium))
                                    .foregroundColor(viewModel.matchStatus == .mismatch ? .orange : Color(hex: "06624A"))
                                    .transition(.opacity)
                            } else if viewModel.matchStatus == .listening {
                                Text("Listening...")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.gray)
                            } else if viewModel.matchStatus == .mismatch {
                                Text("Almost there! Try again.")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.orange)
                            }
                        }
                        .padding(20)
                        .background(Color.ejCardBackground)
                        .cornerRadius(4) // Very sharp
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                        )
                        .opacity(viewModel.currentStep == .hear ? 0.6 : 1.0)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
                }
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
    }
}

#Preview {
    ThreeStepLearningView(viewModel: ThreeStepLearningViewModel(word: VocabularyWord(text: "Hello", difficulty: "Easy")))
}
