

import SwiftUI

struct GameHUD: View {
    let pilotName: String
    let avatarImage: UIImage?
    let score: Int
    let geometry: GeometryProxy
    
    var body: some View {
        VStack {
            HStack {
                HStack(spacing: min(geometry.size.width, geometry.size.height) * 0.015) {
                    if let avatarImage = avatarImage {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .scaledToFill()
                            .frame(
                                width: min(geometry.size.width, geometry.size.height) * 0.06,
                                height: min(geometry.size.width, geometry.size.height) * 0.06
                            )
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.06))
                            .foregroundColor(.primary)
                    }
                    
                    Text(pilotName)
                        .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.03))
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
                .padding(min(geometry.size.width, geometry.size.height) * 0.015)
                .background(Color(.systemBackground).opacity(0.8))
                .cornerRadius(10)
                .padding(.leading, min(geometry.size.width, geometry.size.height) * 0.02)
                
                Spacer()
                
                Text("Score: \(score)")
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.04))
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .padding(min(geometry.size.width, geometry.size.height) * 0.02)
                    .background(Color(.systemBackground).opacity(0.8))
                    .cornerRadius(10)
                    .padding(.trailing, min(geometry.size.width, geometry.size.height) * 0.02)
            }
            Spacer()
        }
    }
}



