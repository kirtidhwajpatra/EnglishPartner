import SwiftUI

struct PracticeVocabularyView: View {
    let onBack: () -> Void
    
    // Sample Data
    let categories: [VocabularyCategory] = [
        VocabularyCategory(title: "Travel Essentials", icon: "airplane", color: .blue, words: ["Airport", "Passport", "Reservation", "Luggage", "Boarding Pass"]),
        VocabularyCategory(title: "Business Talk", icon: "briefcase.fill", color: .purple, words: ["Meeting", "Deadline", "Strategy", "Proposal", "Negotiation"]),
        VocabularyCategory(title: "Food & Dining", icon: "fork.knife", color: .orange, words: ["Menu", "Reservation", "Appetizer", "Cuisine", "Spicy"]),
        VocabularyCategory(title: "Daily Chitchat", icon: "message.fill", color: .green, words: ["Weather", "Weekend", "Hobbies", "Family", "Movies"])
    ]
    
    @State private var selectedCategory: VocabularyCategory?
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.black)
                            .padding()
                    }
                    Spacer()
                    Text("Practice Vocabulary")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.ejDarkerGreen)
                        .padding(.trailing, 40) // Balance back button
                    Spacer()
                }
                .frame(height: 60)
                
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(categories) { category in
                            VocabularyCard(category: category)
                                .onTapGesture {
                                    withAnimation(.spring()) {
                                        selectedCategory = category
                                    }
                                }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .sheet(item: $selectedCategory) { category in
            VocabularyDetailView(category: category)
        }
    }
}

// MARK: - Subviews & Models

struct VocabularyCategory: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let color: Color
    let words: [String]
}

struct VocabularyCard: View {
    let category: VocabularyCategory
    
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: category.icon)
                    .font(.system(size: 24))
                    .foregroundColor(category.color)
            }
            .padding(.trailing, 10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                
                Text("\(category.words.count) words")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.5))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

struct VocabularyDetailView: View {
    let category: VocabularyCategory
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Words to Learn")) {
                    ForEach(category.words, id: \.self) { word in
                        HStack {
                            Text(word)
                                .font(.system(size: 18))
                                .padding(.vertical, 8)
                            Spacer()
                            Button(action: {
                                // Speak word action (AVSpeechSynthesizer placeholder)
                            }) {
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundColor(.ejDarkerGreen)
                            }
                        }
                    }
                }
            }
            .navigationTitle(category.title)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .accentColor(.ejDarkerGreen)
    }
}
