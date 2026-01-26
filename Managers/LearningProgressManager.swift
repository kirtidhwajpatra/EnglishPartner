
import Foundation
import Combine
import FirebaseAuth

class LearningProgressManager: ObservableObject {
    static let shared = LearningProgressManager()
    
    @Published var learnedWordIDs: Set<UUID> = []
    
    private let kBaseKey = "kLearnedWords"
    private var currentUserKey: String? {
        if let uid = Auth.auth().currentUser?.uid {
            return "\(kBaseKey)_\(uid)"
        }
        return nil
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        // Listen for Auth changes to reload data for the correct user
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.load()
        }
        load()
    }
    
    func markAsLearned(wordID: UUID) {
        guard currentUserKey != nil else { return } // Dont save if not logged in? Or save to guest? User implies persistence on sign-in
        learnedWordIDs.insert(wordID)
        save()
    }
    
    func isLearned(wordID: UUID) -> Bool {
        return learnedWordIDs.contains(wordID)
    }
    
    func resetProgress() {
        learnedWordIDs.removeAll()
        save()
    }
    
    private func load() {
        guard let key = currentUserKey else {
            // No user logged in, clear state for safety
            self.learnedWordIDs = []
            return
        }
        
        if let data = UserDefaults.standard.data(forKey: key),
           let ids = try? JSONDecoder().decode(Set<UUID>.self, from: data) {
            self.learnedWordIDs = ids
            print("LearningProgressManager: Loaded \(ids.count) words for user")
        } else {
            self.learnedWordIDs = []
            print("LearningProgressManager: No saved data for user")
        }
    }
    
    private func save() {
        guard let key = currentUserKey else { return }
        
        if let data = try? JSONEncoder().encode(learnedWordIDs) {
            UserDefaults.standard.set(data, forKey: key)
            print("LearningProgressManager: Saved \(learnedWordIDs.count) words for user")
        }
    }
}
