import SwiftUI
import Combine

@MainActor
final class FlightViewModel: ObservableObject {
    private let logger = LoggerService.shared
    @Published var planeState = PlaneState()
    @Published var score: Int = 0
    @Published var isGameActive: Bool = false
    @Published var isTouching: Bool = false
    @Published var obstacles: [Obstacle] = []
    @Published var pilotName: String = ""
    @Published var avatarImage: UIImage?
    @Published var planeColor: Color = .blue
    @Published var planeSize: CGFloat = 40.0
    
    private var physics = PlanePhysics()
    private var updateTask: Task<Void, Never>?
    private var screenHeight: CGFloat = 800.0
    private var screenWidth: CGFloat = 400.0
    private var lastUpdateTime: Date?
    private var gameStartTime: Date?
    private var lastObstacleTime: Date?
    private var obstacleSpeed: CGFloat = 200.0
    private var obstacleSpawnInterval: TimeInterval = 2.0
    private var passedObstacleIds: Set<UUID> = []
    private let initialGapHeight: CGFloat = 0.25
    private let minGapHeight: CGFloat = 0.12
    private let config = PlaneConfig.shared
    private let profile = Profile.shared
    
    private var profileCancellables = Set<AnyCancellable>()
    
    init() {
        updateProfileInfo()
        updateConfigInfo()
        profile.$pilotName
            .assign(to: \.pilotName, on: self)
            .store(in: &profileCancellables)
        profile.$avatarImage
            .assign(to: \.avatarImage, on: self)
            .store(in: &profileCancellables)
        config.$color
            .assign(to: \.planeColor, on: self)
            .store(in: &profileCancellables)
        config.$size
            .assign(to: \.planeSize, on: self)
            .store(in: &profileCancellables)
    }
    
    private func updateProfileInfo() {
        pilotName = profile.pilotName
        avatarImage = profile.avatarImage
    }
    
    private func updateConfigInfo() {
        planeColor = config.color
        planeSize = config.size
    }
    
    func startGame() {
        guard !isGameActive else { return }
        
        planeState.reset()
        score = 0
        obstacles = []
        passedObstacleIds = []
        isGameActive = true
        gameStartTime = Date()
        lastUpdateTime = Date()
        lastObstacleTime = Date()
        
        logger.logGameEvent("Game Started", details: ["pilotName": pilotName])
        
        updateTask = Task {
            while !Task.isCancelled && isGameActive {
                await updateGame()
                try? await Task.sleep(nanoseconds: 16_666_666)
            }
        }
    }
    
    func stopGame() {
        guard isGameActive else { return }
        
        isGameActive = false
        updateTask?.cancel()
        updateTask = nil
        
        var flightTime: TimeInterval = 0
        if let startTime = gameStartTime {
            flightTime = Date().timeIntervalSince(startTime)
            if flightTime > 0 {
                profile.updateFlightTime(flightTime)
            }
        }
        
        if score > 0 {
            profile.updateBestScore(score)
        }
        
        logger.logGameEvent("Game Stopped", details: [
            "score": score,
            "flightTime": String(format: "%.2f", flightTime),
            "obstaclesPassed": obstacles.count
        ])
        
        gameStartTime = nil
    }
    
    func setTouching(_ touching: Bool) {
        isTouching = touching
        physics.setLift(touching ? config.sensitivity : 0.0)
    }
    
    func setScreenHeight(_ height: CGFloat) {
        screenHeight = height
    }
    
    func setScreenWidth(_ width: CGFloat) {
        screenWidth = width
    }
    
    private func updateGame() async {
        guard let lastTime = lastUpdateTime else {
            lastUpdateTime = Date()
            return
        }
        
        let currentTime = Date()
        let deltaTime = currentTime.timeIntervalSince(lastTime)
        lastUpdateTime = currentTime
        
        planeState.update(
            deltaTime: deltaTime,
            gravity: physics.getGravity(),
            lift: physics.liftForce,
            screenHeight: screenHeight
        )
        
        if planeState.positionY <= 0.0 {
            logger.logGameEvent("Ground Collision", details: ["score": score])
            stopGame()
            return
        }
        
        if let lastObstacleTime = lastObstacleTime {
            if currentTime.timeIntervalSince(lastObstacleTime) >= obstacleSpawnInterval {
                spawnObstacle()
                self.lastObstacleTime = currentTime
            }
        } else {
            lastObstacleTime = currentTime
        }
        
        updateObstacles(deltaTime: deltaTime)
        
        if checkCollisions() {
            logger.logGameEvent("Obstacle Collision", details: ["score": score, "obstaclesCount": obstacles.count])
            stopGame()
            return
        }
        
        checkObstaclePassing()
        
        if isGameActive {
            score += 1
        }
    }
    
    private func spawnObstacle() {
        let gapY = CGFloat.random(in: 0.3...0.7)
        
        let currentGapHeight = calculateCurrentGapHeight()
        
        let newObstacle = Obstacle(
            positionX: 1.1,
            gapY: gapY,
            gapHeight: currentGapHeight,
            width: 0.05
        )
        obstacles.append(newObstacle)
    }
    
    private func calculateCurrentGapHeight() -> CGFloat {
        guard let startTime = gameStartTime else {
            return initialGapHeight
        }
        
        let gameDuration = Date().timeIntervalSince(startTime)
        let difficultyIncreaseDuration: TimeInterval = 180.0
        
        let progress = min(1.0, gameDuration / difficultyIncreaseDuration)
        
        let smoothProgress = progress * progress
        
        let currentGapHeight = initialGapHeight - (initialGapHeight - minGapHeight) * smoothProgress
        
        return max(minGapHeight, currentGapHeight)
    }
    
    private func updateObstacles(deltaTime: TimeInterval) {
        for i in obstacles.indices.reversed() {
            obstacles[i].positionX -= CGFloat(obstacleSpeed * deltaTime) / screenWidth
            
            if obstacles[i].positionX < -0.1 {
                obstacles.remove(at: i)
            }
        }
    }
    
    private func checkCollisions() -> Bool {
        let planeY = screenHeight * (1.0 - planeState.positionY)
        let planeX = screenWidth * 0.2
        
        for obstacle in obstacles {
            if obstacle.checkCollision(
                planeX: planeX,
                planeY: planeY,
                planeSize: config.size,
                screenWidth: screenWidth,
                screenHeight: screenHeight
            ) {
                return true
            }
        }
        return false
    }
    
    private func checkObstaclePassing() {
        let planeX = screenWidth * 0.2
        
        for obstacle in obstacles {
            if !passedObstacleIds.contains(obstacle.id) {
                if obstacle.positionX + obstacle.width / 2 < planeX {
                    passedObstacleIds.insert(obstacle.id)
                    score += 10
                    logger.debug("Obstacle passed - obstacleId: \(obstacle.id.uuidString), newScore: \(score)")
                }
            }
        }
    }
}

