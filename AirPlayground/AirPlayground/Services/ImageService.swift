import AVFoundation
import SwiftUI
import PhotosUI

@MainActor
final class ImageService {
    static let shared = ImageService()
    
    private init() {}
    
    func checkPhotoLibraryPermission() async -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        
        switch status {
        case .authorized, .limited:
            return true
        case .notDetermined:
            let newStatus = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            return newStatus == .authorized || newStatus == .limited
        default:
            return false
        }
    }
    
    func checkCameraPermission() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }
    
    func getPermissionErrorMessage(for source: ImageSource) -> String {
        switch source {
        case .camera:
            return "Для использования камеры необходимо разрешить доступ в настройках приложения."
        case .photoLibrary:
            return "Для доступа к галерее необходимо разрешить доступ в настройках приложения."
        }
    }
    
    func loadImage(from item: PhotosPickerItem) async -> UIImage? {
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            return nil
        }
        return UIImage(data: data)
    }
}

enum ImageSource {
    case camera
    case photoLibrary
}

