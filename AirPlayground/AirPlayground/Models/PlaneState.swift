import SwiftUI

struct PlaneState {
    var positionY: CGFloat = 0.5
    var velocityY: CGFloat = 0.0
    var isFlying: Bool = false
    var angle: CGFloat = 0.0
    
    mutating func update(deltaTime: TimeInterval, gravity: CGFloat, lift: CGFloat, screenHeight: CGFloat) {
        if lift > 0 {
            velocityY += lift * CGFloat(deltaTime)
        }
        
        velocityY -= gravity * CGFloat(deltaTime)
        
        let maxVelocity: CGFloat = 800.0
        velocityY = max(-maxVelocity, min(maxVelocity, velocityY))
        
        positionY += velocityY * CGFloat(deltaTime) / screenHeight
        
        positionY = max(0.0, min(1.0, positionY))
        
        if positionY <= 0.0 || positionY >= 1.0 {
            velocityY = 0.0
        }
        
        angle = -atan2(velocityY * 100, 1.0) * 180 / .pi
        angle = max(-30, min(30, angle))
    }
    
    mutating func reset() {
        positionY = 0.5
        velocityY = 0.0
        isFlying = false
        angle = 0.0
    }
}

