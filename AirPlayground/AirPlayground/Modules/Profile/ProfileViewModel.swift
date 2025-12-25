
import Combine
import SwiftUI
import PhotosUI

@MainActor
final class ProfileViewModel: ObservableObject {
    private let logger = LoggerService.shared
    @Published var profile: Profile
    @Published var totalFlightTime: TimeInterval = 0.0
    @Published var bestScore: Int = 0
    @Published var pilotName: String = ""
    @Published var avatarImage: UIImage?
    @Published var showCameraPicker = false
    @Published var showPhotoLibraryPicker = false
    @Published var showPermissionAlert = false
    @Published var permissionMessage = ""
    
    private let imageService = ImageService.shared
    private var profileCancellables = Set<AnyCancellable>()
    
    init() {
        self.profile = Profile.shared
        updateProfileInfo()
        
        profile.$totalFlightTime
            .assign(to: \.totalFlightTime, on: self)
            .store(in: &profileCancellables)
        
        profile.$bestScore
            .assign(to: \.bestScore, on: self)
            .store(in: &profileCancellables)
        
        profile.$pilotName
            .assign(to: \.pilotName, on: self)
            .store(in: &profileCancellables)
        
        profile.$avatarImage
            .assign(to: \.avatarImage, on: self)
            .store(in: &profileCancellables)
    }
    
    private func updateProfileInfo() {
        totalFlightTime = profile.totalFlightTime
        bestScore = profile.bestScore
        pilotName = profile.pilotName
        avatarImage = profile.avatarImage
    }
    
    func updateName(_ name: String) {
        profile.pilotName = name
        logger.logUserAction("Pilot Name Updated", details: ["name": name])
    }
    
    func resetProgress() {
        logger.logUserAction("Progress Reset", details: [
            "previousFlightTime": String(format: "%.2f", totalFlightTime),
            "previousBestScore": bestScore
        ])
        profile.reset()
    }
    
    func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) / 60 % 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    func openCamera() async {
        let hasPermission = await imageService.checkCameraPermission()
        if hasPermission {
            showCameraPicker = true
            logger.logUserAction("Camera Picker Opened")
        } else {
            permissionMessage = imageService.getPermissionErrorMessage(for: .camera)
            showPermissionAlert = true
            logger.warning("Camera permission denied")
        }
    }
    
    func openPhotoLibrary() async {
        let hasPermission = await imageService.checkPhotoLibraryPermission()
        if hasPermission {
            showPhotoLibraryPicker = true
            logger.logUserAction("Photo Library Picker Opened")
        } else {
            permissionMessage = imageService.getPermissionErrorMessage(for: .photoLibrary)
            showPermissionAlert = true
            logger.warning("Photo library permission denied")
        }
    }
    
    func loadPhoto(from item: PhotosPickerItem) async {
        if let image = await imageService.loadImage(from: item) {
            profile.updateAvatar(image)
            logger.logUserAction("Avatar Updated", details: ["source": "Photo Library"])
        } else {
            logger.error("Failed to load photo from PhotosPickerItem")
        }
    }
}

