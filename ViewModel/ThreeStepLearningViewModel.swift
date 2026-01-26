
import Foundation
import Combine
import SwiftUI

enum LearningStep {
    case hear
    case speak
    case verify
    case success
}

enum MatchStatus {
    case none
    case listening
    case processing
    case match
    case mismatch
}

@MainActor
class ThreeStepLearningViewModel: ObservableObject {
    
    // MARK: - Published State
    @Published var currentStep: LearningStep = .hear
    @Published var currentWord: VocabularyWord
    @Published var recognizedText: String = ""
    @Published var matchStatus: MatchStatus = .none
    
    // Managers
    private let speechSynthesizer = SpeechSynthesizerManager.shared
    private let speechRecognizer = SpeechRecognitionManager.shared
    
    // Cancellables
    private var subscribers = Set<AnyCancellable>()
    
    // Navigation Action
    var onFinish: (() -> Void)?
    
    init(word: VocabularyWord) {
        self.currentWord = word
        setupBindings()
        
        // Auto-play TTS on init?
        // Better to wait for view to appear.
    }
    
    private func setupBindings() {
        // Listen to recognized text updates
        speechRecognizer.$recognizedText
            .receive(on: RunLoop.main)
            .sink { [weak self] text in
                guard let self = self else { return }
                
                // Only update if we are actively expecting input or it's a reset
                if self.matchStatus == .listening || text.isEmpty {
                     self.recognizedText = text
                }
                
                // If we are in speak mode and text is not empty, we are technically "hearing" input
                if self.currentStep == .speak && !text.isEmpty && self.matchStatus == .listening {
                    // We could do live verification here or wait for stop
                }
            }
            .store(in: &subscribers)
        
        // Listen to recording state to know when to verify
        speechRecognizer.$isRecording
            .dropFirst() // Ignore initial state
            .receive(on: RunLoop.main)
            .sink { [weak self] isRecording in
                guard let self = self else { return }
                if !isRecording && self.currentStep == .speak {
                    // Recording stopped, verify now
                    self.verifyPronunciation()
                }
            }
            .store(in: &subscribers)
    }
    
    // MARK: - Actions
    
    func onAppear() {
        // Reset state
        recognizedText = ""
        matchStatus = .none
        
        // Step 1: Hear
        // Automatically play the word when view appears
        // Small delay to ensure view transition is done
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.playTargetWord()
        }
    }
    
    func playTargetWord() {
        speechSynthesizer.speak(currentWord.text)
    }
    
    func startListening() {
        // Change state to speak
        currentStep = .speak
        matchStatus = .listening
        recognizedText = ""
        speechRecognizer.startListening()
        
        // Stop listening automatically after 3 seconds of silence or max duration?
        // For simplicity, we can let user stop or use a timer.
        // User requirements say: "Listen for a short duration (2–3 seconds)"
        // Let's implement a timeout to stop automatically.
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
            guard let self = self else { return }
            if self.speechRecognizer.isRecording {
                self.speechRecognizer.stopListening()
            }
        }
    }
    
    func verifyPronunciation() {
        matchStatus = .processing
        
        let target = currentWord.text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let spoken = recognizedText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        print("Verifying: Target='\(target)', Spoken='\(spoken)'")
        
        // Simple containment or equality check
        // "Security Check" -> user might say "Security Check" or just "Security" if partial?
        // Requirement: "Case-insensitive, whitespace-trimmed comparison"
        
        if spoken == target || spoken.contains(target) {
            // Match!
            matchStatus = .match
            handleSuccess()
        } else {
            // Mismatch
            matchStatus = .mismatch
            // "Show friendly retry message"
            // We stay on .speak step essentially but show feedback?
            // Actually, we transition to verify state visually if needed, but here we just update status
        }
    }
    
    private func handleSuccess() {
        // Mark as learned
        LearningProgressManager.shared.markAsLearned(wordID: currentWord.id)
        
        // Trigger haptic
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Transition to success screen after brief delay
        withAnimation {
            currentStep = .success
        }
    }
    
    func retry() {
        withAnimation {
            currentStep = .hear // Or back to .speak?
            // "If mismatch: Show friendly retry message... Allow unlimited retries"
            // Usually re-hearing helps.
            matchStatus = .none
            recognizedText = ""
        }
    }
    
    func finish() {
        onFinish?()
    }
}
