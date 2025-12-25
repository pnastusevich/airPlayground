

import SwiftUI

struct FlightGameView: View {
    let planeState: PlaneState
    let planeSize: CGFloat
    let planeColor: Color
    let pilotName: String
    let avatarImage: UIImage?
    let score: Int
    let obstacles: [Obstacle]
    let onTouchStart: () -> Void
    let onTouchEnd: () -> Void
    let onDisappear: () -> Void
    let geometry: GeometryProxy
    
    var body: some View {
        ZStack {
            PlaneView(
                positionX: geometry.size.width * 0.2,
                positionY: geometry.size.height * (1.0 - planeState.positionY),
                size: planeSize,
                color: planeColor,
                angle: planeState.angle
            )
            
            GameHUD(
                pilotName: pilotName,
                avatarImage: avatarImage,
                score: score,
                geometry: geometry
            )
            
            ForEach(obstacles) { obstacle in
                ObstacleView(
                    obstacle: obstacle,
                    screenWidth: geometry.size.width,
                    screenHeight: geometry.size.height
                )
            }
            
            TouchDetector(
                onTouchStart: onTouchStart,
                onTouchEnd: onTouchEnd
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .allowsHitTesting(true)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in onTouchStart() }
                .onEnded { _ in onTouchEnd() }
        )
        .onDisappear(perform: onDisappear)
    }
}

