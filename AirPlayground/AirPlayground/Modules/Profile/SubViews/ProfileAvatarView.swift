

import SwiftUI

struct ProfileAvatarView: View {
    let avatarImage: UIImage?
    let onTap: () -> Void
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.02) {
            Button(action: onTap) {
                ZStack {
                    if let avatarImage = avatarImage {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.15))
                            .foregroundColor(.accentColor)
                    }
                }
                .frame(
                    width: min(geometry.size.width, geometry.size.height) * 0.2,
                    height: min(geometry.size.width, geometry.size.height) * 0.2
                )
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
            }
            
            Text("Tap to change photo")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

