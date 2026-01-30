import SwiftUI

struct EnglishJiLogoView: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: -1.5) {
            // "ENGL"
            ZStack{
                Text("EnglishPartner2")
                    .font(.system(size: 32, weight: .medium, design: .default))
                    .fontWidth(.compressed)
                    .foregroundColor(.ejTextPrimary)
                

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

