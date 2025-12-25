
import SwiftUI

struct ObstacleView: View {
    let obstacle: Obstacle
    let screenWidth: CGFloat
    let screenHeight: CGFloat
    
    var body: some View {
        let obstacleX = obstacle.positionX * screenWidth
        let obstacleWidth = obstacle.width * screenWidth
        let gapY = obstacle.gapY * screenHeight
        let gapHeight = obstacle.gapHeight * screenHeight
        
        ZStack {
            Rectangle()
                .fill(Color.green)
                .frame(width: obstacleWidth, height: max(0, gapY - gapHeight / 2))
                .position(x: obstacleX, y: max(0, gapY - gapHeight / 2) / 2)
            
            let bottomHeight = max(0, screenHeight - (gapY + gapHeight / 2))
            Rectangle()
                .fill(Color.green)
                .frame(width: obstacleWidth, height: bottomHeight)
                .position(x: obstacleX, y: gapY + gapHeight / 2 + bottomHeight / 2)
        }
    }
}
