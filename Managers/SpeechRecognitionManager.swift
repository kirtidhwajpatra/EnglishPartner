
import Foundation
import Speech
import AVFoundation
import Combine

/// Manages Speech-to-Text (STT) functionality using SFSpeechRecognizer.
/// Handles permissions, audio engine, and recognition tasks.
@MainActor
class SpeechRecognitionManager: ObservableObject {
    static let shared = SpeechRecognitionManager()
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    @Published var isRecording: Bool = false
    @Published var recognizedText: String = ""
    @Published var isAvailable: Bool = false
    @Published var permissionStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined
    
    init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            Task { @MainActor in
                self?.permissionStatus = status
                self?.isAvailable = status == .authorized
            }
        }
    }
    
    /// Starts the speech recognition task.
    /// Resets previous recognition and starts listening correctly.
    func startListening() {
        // Cancel existing task if any
        if recognitionTask != nil {
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        
        // Prepare audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("SpeechRecognitionManager: Audio Session error: \(error)")
            return
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else { return }
        // Keep speaking even if user pauses slightly
        recognitionRequest.shouldReportPartialResults = true
        
        // Input node (Mic)
        let inputNode = audioEngine.inputNode
        
        // Recognition Task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            var isFinal = false
            
            if let result = result {
                self.recognizedText = result.bestTranscription.formattedString
                isFinal = result.isFinal
            }
            
            if error != nil || isFinal {
                self.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                
                self.recognitionRequest = nil
                self.recognitionTask = nil
                
                self.isRecording = false
            }
        }
        
        // Install Tap
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        // Start Engine
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            isRecording = true
            recognizedText = "" // Reset text
        } catch {
            print("SpeechRecognitionManager: Engine start error: \(error)")
        }
    }
    
    /// Stops the speech recognition task.
    func stopListening() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        isRecording = false
    }
    
    func reset() {
        self.recognizedText = ""
        self.isRecording = false
    }

    /// Cancels and cleaning up resources.
    func cancel() {
        if isRecording {
            stopListening()
        }
        recognitionTask?.cancel()
        recognitionTask = nil
        reset()
    }
}
