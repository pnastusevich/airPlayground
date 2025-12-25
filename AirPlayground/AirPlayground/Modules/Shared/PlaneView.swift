
import SwiftUI

struct PlaneView: View {
    let positionX: CGFloat
    let positionY: CGFloat
    let size: CGFloat
    let color: Color
    let angle: Double
    
    var body: some View {
        Image(systemName: "airplane")
            .font(.system(size: size))
            .foregroundColor(color)
            .rotationEffect(.degrees(angle))
            .position(x: positionX, y: positionY)
    }
}
