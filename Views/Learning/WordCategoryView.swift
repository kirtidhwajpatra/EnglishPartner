
import SwiftUI

struct WordCategoryView: View {
    var onBack: () -> Void
    @State private var selectedCategory: WordCategory?
    
    // Grid columns
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ZStack {
            // Background
            Color(red: 0.98, green: 0.98, blue: 0.99).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "06624A")) // Brand Green
                            .padding(12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8)) // Sharp
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2) // Stronger shadow
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                            )
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                Text("What do you want to\nlearn today?")
                    .font(.system(size: 28, weight: .bold)) // Standard
                    .multilineTextAlignment(.leading)
                    .foregroundColor(Color(hex: "06624A"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(WordCategory.allCategories) { category in
                            Button(action: {
                                selectedCategory = category
                            }) {
                                VStack(alignment: .leading, spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 4) // Sharp
                                            .fill(category.color.opacity(0.1))
                                            .frame(width: 50, height: 50)
                                        
                                        Image(systemName: category.icon)
                                            .font(.system(size: 24))
                                            .foregroundColor(category.color)
                                    }
                                    
                                    Text(category.name)
                                        .font(.system(size: 16, weight: .bold)) // Standard
                                        .foregroundColor(Color(hex: "06624A"))
                                        .multilineTextAlignment(.leading)
                                    
                                    Text("\(category.words.count) words")
                                        .font(.system(size: 13, weight: .medium)) // Standard
                                        .foregroundColor(.gray)
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.white)
                                .cornerRadius(4) // Sharp
                                .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2) // Contrast shadow
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .fullScreenCover(item: $selectedCategory) { category in
            WordListView(category: category)
        }
    }
}

#Preview {
    WordCategoryView(onBack: {})
}
