
import Foundation
import SwiftUI

struct WordCategory: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let icon: String // SF Symbol
    let color: Color
    let words: [VocabularyWord]
    
    // Static data for the app
    static let allCategories: [WordCategory] = [
        WordCategory(name: "Travel Essentials", icon: "airplane", color: Color(hex: "06624A"), words: [
            VocabularyWord(text: "Airport", difficulty: "Medium", isLearned: true),
            VocabularyWord(text: "Departure", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Arrival", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Airplane", difficulty: "Hard", isLearned: true),
            VocabularyWord(text: "Flight", difficulty: "Easy", isLearned: true),
            VocabularyWord(text: "Security Check", difficulty: "Medium", isLearned: true),
            VocabularyWord(text: "Cabin Crew", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Take Off", difficulty: "Hard", isLearned: false),
            VocabularyWord(text: "Landing", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Passport", difficulty: "Easy", isLearned: true)
        ]),
        WordCategory(name: "Business Talk", icon: "briefcase.fill", color: Color.blue, words: [
            VocabularyWord(text: "Deadline", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Meeting", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Proposal", difficulty: "Hard", isLearned: false),
            VocabularyWord(text: "Strategy", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Negotiation", difficulty: "Hard", isLearned: false),
            VocabularyWord(text: "Agenda", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Client", difficulty: "Easy", isLearned: false)
        ]),
        WordCategory(name: "Food & Dining", icon: "fork.knife", color: Color.orange, words: [
            VocabularyWord(text: "Reservation", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Appetizer", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Cuisine", difficulty: "Hard", isLearned: false),
            VocabularyWord(text: "Delicious", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Bill", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Recommendation", difficulty: "Hard", isLearned: false)
        ]),
        WordCategory(name: "Daily Life", icon: "sun.max.fill", color: Color.yellow, words: [
            VocabularyWord(text: "Weather", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Traffic", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Grocery", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Exercise", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Relax", difficulty: "Easy", isLearned: false)
        ]),
        WordCategory(name: "Job Interview", icon: "person.text.rectangle.fill", color: Color.purple, words: [
            VocabularyWord(text: "Experience", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Strength", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Weakness", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Career", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Opportunity", difficulty: "Hard", isLearned: false)
        ]),
        WordCategory(name: "Relationships", icon: "heart.fill", color: Color.pink, words: [
            VocabularyWord(text: "Friendship", difficulty: "Medium", isLearned: false),
            VocabularyWord(text: "Date", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Family", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Trust", difficulty: "Easy", isLearned: false),
            VocabularyWord(text: "Commitment", difficulty: "Hard", isLearned: false)
        ])
    ]
}

struct VocabularyWord: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let difficulty: String // "Easy", "Medium", "Hard"
    var isLearned: Bool = false
}
