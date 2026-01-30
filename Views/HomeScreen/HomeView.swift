//
//  HomeView.swift
//  EnglishJi
//
//  Redesigned to match specification - Fixed UI issues
//

import SwiftUI
import FirebaseAuth

struct HomeView: View {
    @ObservedObject var webRTCManager: WebRTCManager
    
    // Current phase
    let currentPhase: AppPhase
    let onConnectTap: (String?) -> Void // Updated to accept optional gender
    let onTextConnectTap: () -> Void // New action for Text mode
    let onReconnectTap: () -> Void // New action for Reconnect
    let onCancelTap: () -> Void
    
    @ObservedObject var userManager = UserManager.shared // Observe updates
    @State private var pendingGender: String? // Store gender for retry after purchase
    
    @State private var showSettings = false
    @State private var showVocabulary = false
    @State private var showDebate = false
    @State private var showGenderSelection = false
    @State private var showPaywall = false
    @State private var showProfile = false
    @State private var showNoMatchAlert = false
    
    var body: some View {
        ZStack {
            // Background
            Color.ejBackground.ignoresSafeArea()
            
            if showVocabulary {
                WordCategoryView(onBack: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        showVocabulary = false
                    }
                })
                .transition(.move(edge: .trailing))
                .zIndex(1)
            } else if showDebate {
                DebateTopicView(onBack: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        showDebate = false
                    }
                }, onStartDebate: { topic in
                    // Close debate screen
                    withAnimation { showDebate = false }
                    // Start generic matchmaking (sending topic as context is V2)
                    onConnectTap(nil)
                })
                .transition(.move(edge: .trailing))
                .zIndex(1)
            } else if currentPhase == .home {
                // Home Screen - Non-scrollable
                homeContent
            } else if currentPhase == .searching {
                // Searching screen
                searchingContent
            }
            
            // Settings Menu Overlay
            if showSettings {
                settingsOverlay
                    .zIndex(2)
            }
            
            // Gender Selection Overlay
            if showGenderSelection {
                genderSelectionOverlay
                    .zIndex(2)
            }
            
            // Gender Paywall Overlay (Replaces standard Paywall for gender flow context)
            if showPaywall {
                GenderPaywallView(isPresented: $showPaywall, onCreditsPurchased: {
                    print("Credits bought, retrying connection...")
                    // Retry connection with the previously selected gender
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if let gender = pendingGender {
                            startConnection(gender: gender)
                        }
                    }
                }, onProPurchased: {
                    AuthManager.shared.upgradeToPro()
                    // Retry connection if Pro purchased
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if let gender = pendingGender {
                            startConnection(gender: gender)
                        }
                    }
                })
                .zIndex(3)
                .transition(.move(edge: .bottom))
            }
            
            // No Match Alert
            if showNoMatchAlert {
                VStack {
                    Spacer()
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.white)
                        Text("No recent caller found")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(Color.black.opacity(0.8))
                    .cornerRadius(30)
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .zIndex(4)
            }
        }
        .fullScreenCover(isPresented: $showProfile) {
            ProfileView()
        }

        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: currentPhase)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showVocabulary)
        .onAppear {
            userManager.fetchUserProfile()
        }
    }
    
    // MARK: - Home Content (Fixed Layout)
    
    private var homeContent: some View {
        VStack(spacing: 0) {
            // Header with title and profile button
            // Header with title and profile button
            // Header
            HStack {
                // Left: Profile Button
                Button(action: {
                    // Open Profile
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        showProfile = true
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.ejLimeGreen)
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "face.smiling")
                            .font(.system(size: 26))
                            .foregroundColor(.ejDarkerGreen)
                    }
                }
                
                Spacer()
                
                // Center: Logo
                EnglishJiLogoView()
                    .padding(.bottom, 1)
                
                Spacer()
                
                // Right: Pro Button
                Button(action: {
                    if !AuthManager.shared.isProMember {
                        withAnimation { showPaywall = true }
                    } else {
                        showProfile = true
                    }
                }) {
                    ZStack {
                        Image(AuthManager.shared.isProMember ? "Pro_color" : "Pro_gray")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 28, height: 28) // Reduced size
                    }
                    .frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .padding(.bottom, 14)
            
            // Main Content Container - distribute space equally
            VStack(spacing: 8) {
                
                // Row 1: Call & Text Cards (Replaces Levels)
                HStack(spacing: 8) {
                    // Call Card (Level 1 Style)
                    Button(action: {
                        onConnectTap(nil) // Default voice search
                    }) {
                        levelCard(title: "Call", color: .ejLimeGreen, textColor: .ejDarkerGreen) {
                             AICompanionFace(state: .constant(.idle), color: .ejDarkerGreen)
                                .scaleEffect(0.8)
                        }
                    }
                    
                    // Text Card (Level 2 Style)
                    Button(action: onTextConnectTap) {
                        levelCard(title: "Text", color: .ejDarkerGreen, textColor: .ejLimeGreen) {
                             AICompanionFace(state: .constant(.idle), color: .ejLimeGreen, isOutlined: true)
                                .scaleEffect(0.8)
                        }
                    }
                }
                .frame(maxHeight: .infinity)
                
                // Row 2: Magic Reconnect Banner
                Button(action: {
                    onReconnectTap()
                }) {
                    HStack(spacing: 0) {
                        Image(systemName: "wand.and.stars") // Closest system image to "magic"
                            .rotationEffect(.degrees(90))
                            .foregroundColor(.ejLimeGreen)
                            .font(.system(size: 18))
                            .padding(.leading, 20)
                        
                        Text("Magic reconnect with last caller")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.ejLimeGreen)
                            .multilineTextAlignment(.leading)
                            .padding(.leading, 12)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)
                        
                        Spacer()
                        
                        Text("Search")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.ejDarkerGreen)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.ejLimeGreen)
                            .clipShape(Capsule())
                            .padding(.trailing, 10)
                    }
                    .frame(height: 70) // Fixed height for banner row
                    .background(Color.ejDarkerGreen)
                    // Sharp edges
                }
                
                // Row 3: Feature Cards (Practice & Debate)
                HStack(spacing: 8) {
                    // Practice Vocabulary
                    Button(action: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            showVocabulary = true
                        }
                    }) {
                        featureCard(title: "Practice\nVocabulary", icon: "crown.fill", color: .ejDarkerGreen, iconColor: .ejLimeGreen, textColor: .white)
                    }
                    
                    // Debate a topic
                    Button(action: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            showDebate = true
                        }
                    }) {
                        featureCard(title: "Debate\na topic", icon: "sparkles", color: .ejLimeGreen, iconColor: .ejDarkerGreen, textColor: .ejDarkerGreen)
                    }
                }
                .frame(maxHeight: .infinity)
                
                // Row 4: Connect w/ Gender
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        showGenderSelection = true
                    }
                }) {
                    ZStack {
                        Color.ejDarkerGreen
                        
                        VStack(spacing: 12) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.ejLimeGreen)
                                .padding(12)
                                .background(
                                    Circle()
                                        .stroke(Color.ejLimeGreen, lineWidth: 2)
                                        .background(Circle().fill(Color.ejLimeGreen.opacity(0.2)))
                                )
                            
                            Text("Connect with expected gender")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.ejLimeGreen)
                        }
                    }
                    // Sharp edges
                }
                .frame(maxHeight: .infinity) // Takes remaining space
            }
            .padding(.horizontal, 10)
            
            // Footer Info
            HStack(spacing: 4) {
                Text("• 40k people are")
                    .foregroundColor(.gray)
                Text("available")
                    .foregroundColor(Color.ejLimeGreen)
                    .fontWeight(.bold)
                Text("now!")
                    .foregroundColor(.gray)
            }
            .font(.system(size: 13))
            .padding(.vertical, 10)
            
            // Banner Ad (Free Users Only)
            if !AuthManager.shared.isProMember {
                BannerAdView(adUnitID: AdsManager.shared.bannerAdUnitID)
                    .frame(width: 320, height: 50)
                    .padding(.bottom, 5)
            }
            
            Spacer().frame(height: 10) // Bottom buffer
        }
        .ignoresSafeArea(.all, edges: .bottom) // Allow footer to sit nicely near bottom
    }
    
    // MARK: - Helper Views
    
    private func levelCard<Content: View>(title: String, color: Color, textColor: Color, @ViewBuilder content: @escaping () -> Content) -> some View {
        ZStack {
            color
            
            VStack(spacing: 10) {
                Spacer()
                content()
                    .frame(width: 100, height: 100)
                Spacer()
                Text(title)
                    .font(.system(size: 24, weight: .bold)) // Larger font for Call/Text
                    .foregroundColor(textColor)
                    .padding(.bottom, 15)
            }
        }
        // Sharp edges
    }
    
    private func featureCard(title: String, icon: String, color: Color, iconColor: Color, textColor: Color) -> some View {
        ZStack {
            color
            
            VStack(spacing: 10) {
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(iconColor)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.center)
                Spacer()
            }
            .padding(.vertical, 10)
        }
        // Sharp edges
    }
    
    // MARK: - Settings Overlay
    
    private var settingsOverlay: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showSettings = false
                    }
                }
            
            // Settings menu
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 12) {
                        // Profile/Account
                        Button(action: {
                            // Profile action
                            showSettings = false
                            // Present Profile View
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                showProfile = true
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "person.circle")
                                    .font(.system(size: 18))
                                Text("Profile")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.ejTextPrimary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.ejCardBackground)
                            .cornerRadius(10)
                            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                        }
                        
                        // Settings
                        Button(action: {
                            // Settings action
                            showSettings = false
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 18))
                                Text("Settings")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.ejTextPrimary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.ejCardBackground)
                            .cornerRadius(10)
                            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                        }
                        
                        // Help
                        Button(action: {
                            // Help action
                            showSettings = false
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "questionmark.circle")
                                    .font(.system(size: 18))
                                Text("Help")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.ejTextPrimary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.ejCardBackground)
                            .cornerRadius(10)
                            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                        }
                        
                        // Sign Out
                        Button(action: {
                            AuthManager.shared.signOut()
                            showSettings = false
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 18))
                                Text("Sign Out")
                                    .font(.system(size: 16, weight: .medium))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.red)
                            .cornerRadius(10)
                            .shadow(color: .red.opacity(0.3), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 100)
                }
                
                Spacer()
            }
        }
        .transition(.opacity)
    }
    
    // MARK: - Searching Content
    
    private var searchingContent: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Sleek Rotating Spinner
            SearchingSpinnerView()
                .scaleEffect(1.2)
            
            Spacer()
            
            // Status text (Connection Phases)
            // Status text (Connection Phases)
            // Status text (Connection Phases)
            VStack(spacing: 16) {
                // 3. Connecting State (Appears last)
                if webRTCManager.connectionState == "Connected" {
                    Text("Connecting...")
                         .font(.system(size: 20, weight: .medium))
                         .foregroundColor(.gray.opacity(0.8))
                         .transition(.opacity.combined(with: .move(edge: .top)))
                }
                
                // 2. Found Someone (Appears middle)
                if webRTCManager.connectionState == "Connecting" || webRTCManager.connectionState == "Connected" {
                    HStack(spacing: 8) {
                        Text(webRTCManager.isReconnecting ? "Yeee! We Found the user" : "Found someone 😍")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.ejDarkerGreen)
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.ejDarkerGreen)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
                
                // 1. Searching State (Always visible)
                HStack(spacing: 8) {
                    Text(webRTCManager.isReconnecting ? "Looking for your last caller" : "Searching")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.ejDarkerGreen)
                    
                    if webRTCManager.connectionState == "Connecting" || webRTCManager.connectionState == "Connected" {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.ejDarkerGreen)
                            .transition(.scale)
                    } else {
                        Text("...")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.ejDarkerGreen)
                    }
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: webRTCManager.connectionState)
            .padding(.bottom, 60)
            
            // Cancel button
            Button(action: onCancelTap) {
                Text("Cancel search")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.294, blue: 0.294)) // #FF4B4B
                    .padding(.vertical, 16)
                    .padding(.horizontal, 50)
                    .background(Color(red: 0.992, green: 0.91, blue: 0.91)) // #FDE8E8
                    .clipShape(Capsule())
            }
            .padding(.bottom, 60)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.ejBackground)
    }
    // MARK: - Gender Selection Overlay
    
    private var genderSelectionOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showGenderSelection = false
                    }
                }
            
            VStack(spacing: 24) {
                Text("Select expected gender")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.ejTextPrimary)
                    .padding(.top, 10)
                
                HStack(spacing: 20) {
                    // Male Option
                    Button(action: {
                        startConnection(gender: "male")
                    }) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.ejLimeGreen.opacity(0.1))
                                    .frame(width: 80, height: 80)
                                
                                Text("👨")
                                    .font(.system(size: 40))
                            }
                            
                            Text("Male")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.ejTextPrimary)
                        }
                        .frame(width: 120, height: 140)
                        .background(Color.ejCardBackground)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.ejLimeGreen, lineWidth: 1)
                        )
                    }
                    
                    // Female Option
                    Button(action: {
                        startConnection(gender: "female")
                    }) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.ejLimeGreen.opacity(0.1))
                                    .frame(width: 80, height: 80)
                                
                                Text("👩")
                                    .font(.system(size: 40))
                            }
                            
                            Text("Female")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.ejTextPrimary)
                        }
                        .frame(width: 120, height: 140)
                        .background(Color.ejCardBackground)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.ejLimeGreen, lineWidth: 1)
                        )
                    }
                }
                
                // Any Gender Option
                Button(action: {
                    startConnection(gender: nil)
                }) {
                    Text("Any Gender")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 20)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                }
            }
            .padding(30)
            .background(Color.ejCardBackground)
            .cornerRadius(24)
            .shadow(radius: 20)
            .padding(.horizontal, 40)
        }
        .transition(.opacity)
    }
    
    private func startConnection(gender: String?) {
        // Dismiss overlay
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showGenderSelection = false
        }
        
        let userManager = UserManager.shared
        let isPro = AuthManager.shared.isProMember
        let credits = userManager.currentUserProfile?.genderCallCredits ?? 0
        
        // Store for retry
        if gender != nil {
            self.pendingGender = gender
        }
        
        // Check for Pro requirement or Credits logic
        if let gender = gender {
            if !isPro && credits <= 0 {
                // Show NEW Paywall after dismissal animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        showPaywall = true
                    }
                }
                return
            }
            
            // If user has credits but not Pro, consume credit
            if !isPro && credits > 0 {
                userManager.decreaseGenderCredit()
            }
        }
        
        // Slight delay to allow animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onConnectTap(gender)
        }
    }
}

#Preview {
    HomeView(
        webRTCManager: WebRTCManager(),
        currentPhase: .home,
        onConnectTap: { _ in },
        onTextConnectTap: {},
        onReconnectTap: {},
        onCancelTap: {}
    )
}

struct SearchingSpinnerView: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        SVGStarShape()
            // Sleek grayish color matching the image reference
            .fill(Color(red: 0.85, green: 0.85, blue: 0.85))
            .frame(width: 140, height: 140)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
    }
}
