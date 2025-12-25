
import SwiftUI

struct ChallengeCard: View {
    let challenge: Challenge
    let geometry: GeometryProxy
    let onStart: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: min(geometry.size.width, geometry.size.height) * 0.015) {
            HStack {
                Text(challenge.title)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.04))
                Spacer()
                if challenge.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.04))
                        .foregroundColor(.green)
                }
            }
            
            Text(challenge.description)
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                .foregroundColor(.secondary)
            
            Button(action: onStart) {
                Text(challenge.isCompleted ? "Retry" : "Start")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, min(geometry.size.width, geometry.size.height) * 0.02)
                    .frame(maxWidth: .infinity)
                    .background(challenge.isCompleted ? Color.orange : Color.blue)
                    .cornerRadius(10)
            }
        }
        .padding(min(geometry.size.width, geometry.size.height) * 0.02)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
