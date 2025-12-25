
import SwiftUI

struct GameBackground: View {
    let geometry: GeometryProxy
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color("gradientColor"),
                    Color("gradientSecondColor")],
                startPoint: .top,
                endPoint: .bottom
            )
            
            VStack(spacing: 0) {
                Image("imagesSky")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width)
                Spacer()
            }
            .ignoresSafeArea(edges: .top)
            
            VStack(spacing: 0) {
                Spacer()
                Image("imagesBottom")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width)
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}
