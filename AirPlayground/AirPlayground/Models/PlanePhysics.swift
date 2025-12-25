import SwiftUI

struct PlanePhysics {
    var gravity: CGFloat = 400.0
    var liftForce: CGFloat = 0.0
    var isGravityEnabled: Bool = true
    
    mutating func setLift(_ value: CGFloat) {
        liftForce = value
    }
    
    func getGravity() -> CGFloat {
        return isGravityEnabled ? gravity : 0.0
    }
}

