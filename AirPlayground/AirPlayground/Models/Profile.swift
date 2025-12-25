import Combine
import SwiftUI

class Profile: ObservableObject {
    private let logger = LoggerService.shared
    @Published var pilotName: String = "Pilot"
    @Published var totalFlightTime: TimeInterval = 0.0
    @Published var bestScore: Int = 0
    @Published var avatarImage: UIImage?
    
    static let shared = Profile()
    
    private init() {
        load()
    }
    
    func updateFlightTime(_ time: TimeInterval) {
        guard time > 0 else { return }
        totalFlightTime += time
        logger.logDataOperation("Flight Time Updated", details: [
            "addedTime": String(format: "%.2f", time),
            "totalTime": String(format: "%.2f", totalFlightTime)
        ])
        save()
    }
    
    func updateBestScore(_ score: Int) {
        guard score > bestScore else { return }
        let previousScore = bestScore
        bestScore = score
        logger.logDataOperation("Best Score Updated", details: [
            "previousScore": previousScore,
            "newScore": score
        ])
        save()
    }
    
    func updateName(_ name: String) {
        pilotName = name
        logger.logDataOperation("Pilot Name Saved", details: ["name": name])
        save()
    }
    
    func reset() {
        pilotName = "Pilot"
        totalFlightTime = 0.0
        bestScore = 0
        avatarImage = nil
        
        UserDefaults.standard.removeObject(forKey: "totalFlightTime")
        UserDefaults.standard.removeObject(forKey: "bestScore")
        UserDefaults.standard.removeObject(forKey: "avatarImage")
        
        save()
    }
    
    func updateAvatar(_ image: UIImage?) {
        avatarImage = image
        logger.logDataOperation("Avatar Saved", details: ["hasImage": image != nil])
        save()
    }
    
    private func save() {
        logger.debug("Profile data saved")
        UserDefaults.standard.set(pilotName, forKey: "pilotName")
        UserDefaults.standard.set(totalFlightTime, forKey: "totalFlightTime")
        UserDefaults.standard.set(bestScore, forKey: "bestScore")
        
        if let avatarImage = avatarImage,
           let imageData = avatarImage.jpegData(compressionQuality: 0.8) {
            UserDefaults.standard.set(imageData, forKey: "avatarImage")
        } else {
            UserDefaults.standard.removeObject(forKey: "avatarImage")
        }
    }
    
    private func load() {
        pilotName = UserDefaults.standard.string(forKey: "pilotName") ?? "Pilot"
        totalFlightTime = UserDefaults.standard.double(forKey: "totalFlightTime")
        bestScore = UserDefaults.standard.integer(forKey: "bestScore")
        
        if let imageData = UserDefaults.standard.data(forKey: "avatarImage"),
           let image = UIImage(data: imageData) {
            avatarImage = image
        }
        
        logger.logDataOperation("Profile Loaded", details: [
            "pilotName": pilotName,
            "totalFlightTime": String(format: "%.2f", totalFlightTime),
            "bestScore": bestScore,
            "hasAvatar": avatarImage != nil
        ])
    }
}

