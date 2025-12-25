
import SwiftUI

struct ChallengeGameView: View {
    let challenge: Challenge
    let planeState: PlaneState
    let planeSize: CGFloat
    let planeColor: Color
    let challengeTime: TimeInterval
    let onTouchStart: () -> Void
    let onTouchEnd: () -> Void
    let onCancel: () -> Void
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: 0) {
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
                
                VStack(spacing: 0) {
                    Spacer()
                    Image("imagesBottom")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geometry.size.width)
                }
                
                ChallengeZoneView(challenge: challenge, geometry: geometry)
                
                PlaneView(
                    positionX: geometry.size.width * 0.2,
                    positionY: geometry.size.height * 0.7 * (1.0 - planeState.positionY),
                    size: planeSize,
                    color: planeColor,
                    angle: planeState.angle
                )
            }
            .frame(height: geometry.size.height * 0.7)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in onTouchStart() }
                    .onEnded { _ in onTouchEnd() }
            )
            
            VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.02) {
                Text(challenge.title)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.04))
                
                Text(challenge.description)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                    .foregroundColor(.secondary)
                
                ProgressView(value: challenge.progress)
                    .progressViewStyle(LinearProgressViewStyle())
                
                Text("Time: \(Int(challengeTime))s")
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.02))
                
                Button(action: onCancel) {
                    Text("Cancel")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical, min(geometry.size.width, geometry.size.height) * 0.02)
                        .frame(maxWidth: .infinity)
                        .background(Color.red)
                        .cornerRadius(10)
                }
            }
            .padding(min(geometry.size.width, geometry.size.height) * 0.02)
            .background(Color(.systemBackground))
        }
    }
}

