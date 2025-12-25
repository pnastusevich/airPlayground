import SwiftUI

struct ChallengeZoneView: View {
    let challenge: Challenge
    let geometry: GeometryProxy
    
    var body: some View {
        Group {
            if case .stayInZone(_, let zoneY, let zoneHeight) = challenge.type {
                Rectangle()
                    .fill(Color.yellow.opacity(0.3))
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height * 0.7 * zoneHeight
                    )
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height * 0.7 * (1.0 - zoneY - zoneHeight / 2)
                    )
            }
            
            if case .flyAbove(let lineY, _) = challenge.type {
                Rectangle()
                    .fill(Color.red.opacity(0.5))
                    .frame(
                        width: geometry.size.width,
                        height: max(1, min(geometry.size.width, geometry.size.height) * 0.003)
                    )
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height * 0.7 * (1.0 - lineY)
                    )
            }
            
            if case .flyBelow(let lineY, _) = challenge.type {
                Rectangle()
                    .fill(Color.blue.opacity(0.5))
                    .frame(
                        width: geometry.size.width,
                        height: max(1, min(geometry.size.width, geometry.size.height) * 0.003)
                    )
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height * 0.7 * (1.0 - lineY)
                    )
            }
            
            if case .stayInRange(let minY, let maxY, _) = challenge.type {
                Rectangle()
                    .fill(Color.green.opacity(0.3))
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height * 0.7 * (maxY - minY)
                    )
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height * 0.7 * (1.0 - (minY + maxY) / 2)
                    )
            }
            
            if case .quickAltitudeChange(let targetY, _) = challenge.type {
                Rectangle()
                    .fill(Color.orange.opacity(0.5))
                    .frame(
                        width: geometry.size.width,
                        height: max(1, min(geometry.size.width, geometry.size.height) * 0.003)
                    )
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height * 0.7 * (1.0 - targetY)
                    )
            }
        }
    }
}

