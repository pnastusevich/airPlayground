
import SwiftUI

struct HangarPreviewView: View {
    let planeSize: CGFloat
    let planeColor: Color
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.03) {
            Text("Preview")
                .font(.headline)
            
            ZStack {
                Rectangle()
                    .fill(Color(.systemGray5))
                    .frame(height: min(geometry.size.width, geometry.size.height) * 0.25)
                    .cornerRadius(12)
                
                PlaneView(
                    positionX: geometry.size.width * 0.5,
                    positionY: min(geometry.size.width, geometry.size.height) * 0.125,
                    size: planeSize,
                    color: planeColor,
                    angle: 0
                )
            }
        }
        .padding(min(geometry.size.width, geometry.size.height) * 0.02)
    }
}
