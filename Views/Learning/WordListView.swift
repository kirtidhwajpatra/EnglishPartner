
import SwiftUI

struct WordListView: View {
    let category: WordCategory
    @State private var selectedWord: VocabularyWord?
    @ObservedObject var progressManager = LearningProgressManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.98, green: 0.98, blue: 0.99).ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "06624A"))
                            .padding(12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8)) // Sharp
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2) // Contrast
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                            )
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Text(category.name)
                    .font(.system(size: 28, weight: .bold)) // Standard font
                    .foregroundColor(Color(hex: "06624A"))
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(Array(category.words.enumerated()), id: \.element.id) { index, word in
                            let isLearned = progressManager.isLearned(wordID: word.id)
                            
                            Button(action: {
                                selectedWord = word
                            }) {
                                HStack(spacing: 16) {
                                    // Index Circle
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 4) // Sharp
                                            .fill(isLearned ? Color(hex: "BDE00E") : Color.gray.opacity(0.1))
                                            .frame(width: 32, height: 32)
                                        
                                        if isLearned {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(Color(hex: "06624A"))
                                        } else {
                                            Text("\(index + 1)")
                                                .font(.system(size: 14, weight: .bold)) // Standard
                                                .foregroundColor(.gray)
                                        }
                                    }
                                    
                                    Text(word.text)
                                        .font(.system(size: 18, weight: .semibold)) // Standard
                                        .foregroundColor(Color(hex: "06624A"))
                                    
                                    Spacer()
                                    
                                    // Difficulty Tag
                                    Text(word.difficulty.uppercased())
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(difficultyColor(word.difficulty))
                                        .padding(.vertical, 4)
                                        .padding(.horizontal, 8)
                                        .background(difficultyColor(word.difficulty).opacity(0.1))
                                        .cornerRadius(4) // Sharp
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.gray.opacity(0.3))
                                }
                                .padding(16)
                                .background(Color.white)
                                .cornerRadius(4) // Sharp (was 12)
                                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2) // Contrast
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                                )
                                .padding(.horizontal, 24)
                            }
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }

        .fullScreenCover(item: $selectedWord) { word in
            ThreeStepLearningView(viewModel: ThreeStepLearningViewModel(word: word))
        }
    }
    
    func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty {
        case "Easy": return Color(hex: "06624A") // Green
        case "Medium": return Color.orange
        case "Hard": return Color.red
        default: return .gray
        }
    }
}

#Preview {
    WordListView(category: WordCategory.allCategories[0])
}
