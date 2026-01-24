import SwiftUI

struct EnglishJiLogoView: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: -1.5) {
            // "ENGL"
            ZStack{
                Text("ENGLISHH..")
                    .font(.system(size: 32, weight: .medium, design: .default))
                    .fontWidth(.compressed)
                    .foregroundColor(.ejDarkerGreen)
                
                StarBadge()
                    .offset(x: -3, y: -15.5) // Lowered position
            }
            
                
            }
            .zIndex(1)
            
        }
    }


#Preview {
    EnglishJiLogoView()
        .padding()
        .background(Color.white)
}


struct StarBadge: View {
    var body: some View {
        ZStack {
            SVGStarShape()
                .stroke(Color.white, lineWidth: 2.5)
                .frame(width: 15, height: 15)

            SVGStarShape()
                .fill(Color.ejLimeGreen)
                .frame(width: 13, height: 13)
        }
    }
}
