
import SwiftUI

struct ChallengeListView: View {
    let challenges: [Challenge]
    let onStartChallenge: (Challenge) -> Void
    let geometry: GeometryProxy
    
    var body: some View {
        ScrollView {
            VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.03) {
                ForEach(challenges) { challenge in
                    ChallengeCard(
                        challenge: challenge,
                        geometry: geometry,
                        onStart: {
                            onStartChallenge(challenge)
                        }
                    )
                }
            }
            .padding(min(geometry.size.width, geometry.size.height) * 0.02)
        }
    }
}

