import SwiftUI

struct CallInProgressView: View {

    @ObservedObject var webRTCManager: WebRTCManager
    
    // Data passed from RootView
    var callDuration: String
    
    // Actions passed from RootView
    var onMinimize: () -> Void
    var onEndCall: () -> Void

    // Local UI State
    @State private var isMuted = false
    @State private var isSpeakerOn = false
    
    // Configuration
    let partnerName: String = "Veena Singh"
    let partnerLocation: String = "Delhi, India"
    let partnerImageURL: String = "https://i.pravatar.cc/300?img=5"

    var body: some View {
        ZStack {
            // 1. Background
            Color.white.ignoresSafeArea()
            
            // 2. Content
            VStack(spacing: 0) {
                
                // --- Ad Placeholder (Top) ---
                Spacer()
                
                Rectangle()
                    .fill(Color(white: 0.9)) // Light gray placeholder
                    .frame(width: 300, height: 350)
                    .overlay(
                        Text("Ad")
                            .font(.system(size: 20))
                            .foregroundColor(.gray)
                    )
                
                Spacer()

                // --- Timer & Controls ---
                VStack(spacing: 16) {
                    
                    // Timer
                    Text(callDuration)
                        .font(.system(size: 36, weight: .regular))
                        .foregroundColor(Color(hex: "06624A")) // ejDarkerGreen equivalent
                        .monospacedDigit()
                    
                    // Controls Row (Mic - Wave - Speaker)
                    HStack(spacing: 24) {
                        // Mute Button
                        Button {
                            toggleMute()
                        } label: {
                            Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                                .font(.system(size: 28))
                                .foregroundColor(Color(hex: "06624A"))
                        }
                        
                        // Waveform
                        TimelineView(.animation) { context in
                            let time = context.date.timeIntervalSinceReferenceDate
                            let phase = CGFloat(time * 0.8)
                            
                            WaveformShape(
                                phase: phase,
                                amplitude: isMuted ? 0.0 : 1.0
                            )
                            .stroke(
                                Color(hex: "06624A"), // ejDarkerGreen
                                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                            )
                            .frame(width: 100, height: 20) // Slightly taller
                        }

                        // Speaker Button
                        Button {
                            toggleSpeaker()
                        } label: {
                            Image(systemName: isSpeakerOn ? "speaker.wave.3.fill" : "speaker.wave.3.fill") // Use fill for active?
                                .font(.system(size: 28))
                                .foregroundColor(Color(hex: "06624A"))
                                .opacity(isSpeakerOn ? 1.0 : 0.5) // Dim if off? Or just consistent? Reference shows both solid. I'll make them solid.
                        }
                    }
                }
                .padding(.bottom, 60)
                
                // --- End Call Button ---
                Button {
                    onEndCall()
                } label: {
                    Text("End Call")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 40)
                        .background(Color(red: 1.0, green: 0.35, blue: 0.35)) // Soft Red #FF5959 approx
                        .clipShape(Capsule())
                }
                .padding(.bottom, 40)
                
                // Home Indicator Spacing
                Spacer().frame(height: 10)
            }
        }
    }

    // MARK: - Local Actions
    private func toggleMute() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        isMuted.toggle()
        webRTCManager.toggleMute(isMuted: isMuted)
    }

    private func toggleSpeaker() {
        isSpeakerOn.toggle()
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        // Toggle logic here
    }
}

// MARK: - Waveform Shape Definition
// Keeping it here allows CallInProgressView and FloatingCallBubble (if in same file) to share it.
// If FloatingCallBubble is in a separate file, this needs to be public or in its own file.
struct WaveformShape: Shape {
    var phase: CGFloat
    var amplitude: CGFloat

    var animatableData: CGFloat {
        get { amplitude }
        set { amplitude = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let midY = height / 2

        let xStep: CGFloat = 1
        let frequency = (CGFloat.pi * 2 * 4) / width // ~4 peaks
        let maxWaveHeight = height * 0.45

        for x in stride(from: 0, through: width, by: xStep) {
            let relativeX = x / width
            
            // Base sine wave
            let baseWave = sin(x * frequency - phase)
            
            // Hanning Window (tapers edges)
            let envelope = 0.5 * (1 - cos(2 * CGFloat.pi * relativeX))
            
            let waveY = baseWave * envelope * maxWaveHeight * amplitude
            let y = midY - waveY

            if x == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        return path
    }
}

#Preview {
    CallInProgressView(
        webRTCManager: WebRTCManager(),
        callDuration: "03:45",
        onMinimize: {},
        onEndCall: {}
    )
}
