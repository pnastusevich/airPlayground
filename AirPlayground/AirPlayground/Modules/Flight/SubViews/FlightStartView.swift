
import SwiftUI

struct FlightStartView: View {
    let score: Int
    let onStart: () -> Void
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: geometry.size.height * 0.03) {
            Image(systemName: "airplane")
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.15))
                .foregroundColor(.accentColor)
            
            Text("AirPlayground")
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.06))
                .fontWeight(.bold)
                .foregroundColor(.black)
            
            Text("Hold the screen to ascend")
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, geometry.size.width * 0.1)
            
            Button(action: onStart) {
                Text("Start Flight")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, geometry.size.height * 0.02)
                    .padding(.horizontal, geometry.size.width * 0.1)
                    .frame(maxWidth: min(geometry.size.width * 0.7, 300))
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
            
            if score > 0 {
                Text("Last Score: \(score)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

