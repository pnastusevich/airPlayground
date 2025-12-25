
import SwiftUI

struct ChallengesView: View {
    @StateObject private var viewModel = ChallengesViewModel()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    if let activeChallenge = viewModel.activeChallenge, viewModel.isChallengeActive {
                        ChallengeGameView(
                            challenge: activeChallenge,
                            planeState: viewModel.planeState,
                            planeSize: viewModel.planeSize,
                            planeColor: viewModel.planeColor,
                            challengeTime: viewModel.challengeTime,
                            onTouchStart: { viewModel.setTouching(true) },
                            onTouchEnd: { viewModel.setTouching(false) },
                            onCancel: { viewModel.stopChallenge() },
                            geometry: geometry
                        )
                    } else {
                        ChallengeListView(
                            challenges: viewModel.challenges,
                            onStartChallenge: { viewModel.startChallenge($0) },
                            geometry: geometry
                        )
                    }
                }
                .onAppear {
                    viewModel.setScreenHeight(geometry.size.height * 0.7)
                }
                .onChange(of: geometry.size.height) { oldValue, newValue in
                    viewModel.setScreenHeight(newValue * 0.7)
                }
            }
            .navigationTitle("Challenges")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}


