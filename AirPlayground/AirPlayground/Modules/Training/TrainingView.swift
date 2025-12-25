
import SwiftUI

struct TrainingView: View {
    @StateObject private var viewModel = TrainingViewModel()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    ZStack {
                        LinearGradient(
                            colors: [
                                Color("gradientColor"),
                                Color("gradientSecondColor")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        
                        VStack(spacing: 0) {
                            Spacer()
                            Image("imagesBottom")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width)
                        }
                        
                        if viewModel.isFlying {
                            ForEach(viewModel.obstacles) { obstacle in
                                ObstacleView(
                                    obstacle: obstacle,
                                    screenWidth: geometry.size.width,
                                    screenHeight: geometry.size.height * 0.7
                                )
                            }
                        }
                        
                        if viewModel.isFlying {
                            PlaneView(
                                positionX: geometry.size.width * 0.2,
                                positionY: geometry.size.height * 0.7 * (1.0 - viewModel.planeState.positionY),
                                size: viewModel.planeSize,
                                color: viewModel.planeColor,
                                angle: viewModel.planeState.angle
                            )
                        }
                    }
                    .frame(height: geometry.size.height * 0.7)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in viewModel.setTouching(true) }
                            .onEnded { _ in viewModel.setTouching(false) }
                    )
                    
                    TrainingControlsView(
                        isFlying: viewModel.isFlying,
                        speed: viewModel.speed,
                        isGravityEnabled: viewModel.isGravityEnabled,
                        onStartStop: {
                            if viewModel.isFlying {
                                viewModel.stopFlight()
                            } else {
                                viewModel.startFlight()
                            }
                        },
                        onReset: { viewModel.resetPosition() },
                        onSpeedChange: { viewModel.setSpeed($0) },
                        onGravityToggle: { viewModel.setGravityEnabled($0) },
                        geometry: geometry
                    )
                }
                .onAppear {
                    viewModel.setScreenHeight(geometry.size.height * 0.7)
                    viewModel.setScreenWidth(geometry.size.width)
                }
                .onChange(of: geometry.size.height) { oldValue, newValue in
                    viewModel.setScreenHeight(newValue * 0.7)
                }
                .onChange(of: geometry.size.width) { oldValue, newValue in
                    viewModel.setScreenWidth(newValue)
                }
            }
            .navigationTitle("Training")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}


