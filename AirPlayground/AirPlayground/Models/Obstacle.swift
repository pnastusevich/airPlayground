
import Foundation
import SwiftUI

struct Obstacle: Identifiable {
    let id = UUID()
    var positionX: CGFloat
    var gapY: CGFloat
    var gapHeight: CGFloat = 0.25
    var width: CGFloat = 0.05
    
    func checkCollision(planeX: CGFloat, planeY: CGFloat, planeSize: CGFloat, screenWidth: CGFloat, screenHeight: CGFloat) -> Bool {
        let obstacleScreenX = positionX * screenWidth
        let obstacleScreenWidth = width * screenWidth
        let obstacleLeft = obstacleScreenX - obstacleScreenWidth / 2
        let obstacleRight = obstacleScreenX + obstacleScreenWidth / 2
        
        let planeHalfSize = planeSize / 2
        let planeLeft = planeX - planeHalfSize
        let planeRight = planeX + planeHalfSize
        let planeTop = planeY - planeHalfSize
        let planeBottom = planeY + planeHalfSize
        
        guard planeRight > obstacleLeft && planeLeft < obstacleRight else {
            return false
        }
        
        let gapTop = gapY * screenHeight - (gapHeight * screenHeight) / 2
        let gapBottom = gapY * screenHeight + (gapHeight * screenHeight) / 2

        if planeBottom > 0 && planeTop < gapTop {
            return true
        }
        
        if planeTop < screenHeight && planeBottom > gapBottom {
            return true
        }
        
        return false
    }
}

