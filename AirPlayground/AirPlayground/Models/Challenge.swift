

import Foundation

struct Challenge: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    var isCompleted: Bool = false
    var progress: Double = 0.0
    
    enum ChallengeType {
        case stayInZone(duration: TimeInterval, zoneY: CGFloat, zoneHeight: CGFloat)
        case flyAbove(lineY: CGFloat, duration: TimeInterval)
        case flyBelow(lineY: CGFloat, duration: TimeInterval)
        case avoidGround(duration: TimeInterval)
        case stayInRange(minY: CGFloat, maxY: CGFloat, duration: TimeInterval)
        case quickAltitudeChange(targetY: CGFloat, duration: TimeInterval)
    }
    
    var type: ChallengeType
}

