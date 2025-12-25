
import SwiftUI

struct FlightView: View {
    @StateObject private var viewModel = FlightViewModel()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    GameBackground(geometry: geometry)
                    
                    if viewModel.isGameActive {
                        ForEach(viewModel.obstacles) { obstacle in
                            ObstacleView(
                                obstacle: obstacle,
                                screenWidth: geometry.size.width,
                                screenHeight: geometry.size.height
                            )
                        }
                    }
                    
                    if viewModel.isGameActive {
                        FlightGameView(
                            planeState: viewModel.planeState,
                            planeSize: viewModel.planeSize,
                            planeColor: viewModel.planeColor,
                            pilotName: viewModel.pilotName,
                            avatarImage: viewModel.avatarImage,
                            score: viewModel.score,
                            obstacles: [],
                            onTouchStart: { viewModel.setTouching(true) },
                            onTouchEnd: { viewModel.setTouching(false) },
                            onDisappear: { viewModel.stopGame() },
                            geometry: geometry
                        )
                    } else {
                        FlightStartView(
                            score: viewModel.score,
                            onStart: { viewModel.startGame() },
                            geometry: geometry
                        )
                    }
                }
                .onAppear {
                    viewModel.setScreenHeight(geometry.size.height)
                    viewModel.setScreenWidth(geometry.size.width)
                }
                .onChange(of: geometry.size.height) { oldValue, newValue in
                    viewModel.setScreenHeight(newValue)
                }
                .onChange(of: geometry.size.width) { oldValue, newValue in
                    viewModel.setScreenWidth(newValue)
                }
            }
            .navigationTitle("Flight")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
