import SwiftUI
import GoogleMobileAds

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
    
    // Safety States
    @State private var showBlockAlert = false
    @State private var showReportSheet = false
    @State private var reportReason = ""
    @State private var showReportSuccessAlert = false
    
    // Configuration
    let partnerName: String = "Veena Singh"
    let partnerLocation: String = "Delhi, India"
    let partnerImageURL: String = "https://i.pravatar.cc/300?img=5"

    var body: some View {
        ZStack {
            // 1. Background
            Color.ejBackground.ignoresSafeArea()
            
            // 2. Content
            VStack(spacing: 0) {
                
                // --- Header (Ad & Safety) ---
                HStack {
                    Spacer()
                    
                    // Safety Menu
                    Menu {
                        Button(role: .destructive) {
                            showBlockAlert = true
                        } label: {
                            Label("Block User", systemImage: "hand.raised.fill")
                        }
                        
                        Button {
                            showReportSheet = true
                        } label: {
                            Label("Report User", systemImage: "exclamationmark.bubble.fill")
                        }
                    } label: {
                        Image(systemName: "exclamationmark.shield.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .clipShape(Circle())
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 20)
                }
                
                Spacer()
                
                // Ad Container (Medium Rectangle)
                if !AuthManager.shared.isProMember {
                    BannerAdView(adUnitID: AdsManager.shared.callMRECTAdUnitID, adSize: AdSizeMediumRectangle)
                        .frame(width: 300, height: 250)
                        .padding(.vertical, 20)
                } else {
                    Spacer().frame(height: 50)
                }
                
                Spacer()

                // --- Timer & Controls ---
                VStack(spacing: 16) {
                    
                    // Timer
                    Text(callDuration)
                        .font(.system(size: 36, weight: .regular))
                        .foregroundColor(.ejTextPrimary)
                        .monospacedDigit()
                    
                    // Controls Row (Mic - Wave - Speaker)
                    HStack(spacing: 24) {
                        // Mute Button
                        Button {
                            toggleMute()
                        } label: {
                            Image(systemName: isMuted ? "mic.slash.fill" : "mic.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.ejAccent)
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
                                Color.ejAccent, // Deep Green / Lime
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
                                .foregroundColor(.ejAccent)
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
        .alert("Block User", isPresented: $showBlockAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Block", role: .destructive) {
                let partnerId = webRTCManager.lastCallPartnerId
                if !partnerId.isEmpty {
                    UserManager.shared.blockUser(blockedUserId: partnerId)
                    onEndCall() // End call immediately
                }
            }
        } message: {
            Text("Are you sure? This will end the call and prevent future matches with this user.")
        }
        .sheet(isPresented: $showReportSheet) {
            VStack(spacing: 20) {
                Text("Report User")
                    .font(.headline)
                    .padding(.top)
                
                TextField("Reason for reporting...", text: $reportReason)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                Button("Submit Report") {
                    let partnerId = webRTCManager.lastCallPartnerId
                    if !partnerId.isEmpty {
                        UserManager.shared.reportUser(reportedUserId: partnerId, reason: reportReason)
                        showReportSheet = false
                        showReportSuccessAlert = true
                        reportReason = ""
                    }
                }
                .disabled(reportReason.isEmpty)
                .buttonStyle(.borderedProminent)
                
                Spacer()
            }
            .padding()
            .presentationDetents([.medium])
        }
        .alert("Report Sent", isPresented: $showReportSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Thank you. We will review this user.")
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
