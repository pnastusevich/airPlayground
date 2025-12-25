

import SwiftUI

struct HangarView: View {
    @StateObject private var viewModel = HangarViewModel()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.04) {
                        HangarPreviewView(
                            planeSize: viewModel.planeSize,
                            planeColor: viewModel.planeColor,
                            geometry: geometry
                        )
                        
                        VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.03) {
                            HangarColorCard(
                                geometry: geometry,
                                colorBinding: Binding(
                                    get: { viewModel.planeColor },
                                    set: { viewModel.updateColor($0) }
                                ),
                                onColorChange: { viewModel.updateColor($0) }
                            )
                            
                            HangarSettingsCard(
                                title: "Size",
                                value: "\(Int(viewModel.planeSize))",
                                valueBinding: Binding(
                                    get: { viewModel.planeSize },
                                    set: { viewModel.updateSize($0) }
                                ),
                                range: 20...80,
                                geometry: geometry
                            )
                            
                            HangarSettingsCard(
                                title: "Flight Speed",
                                value: "\(Int(viewModel.baseSpeed))",
                                valueBinding: Binding(
                                    get: { viewModel.baseSpeed },
                                    set: { viewModel.updateSpeed($0) }
                                ),
                                range: 100...1000,
                                geometry: geometry
                            )
                            
                            HangarSettingsCard(
                                title: "Sensitivity",
                                value: "\(Int(viewModel.sensitivity))",
                                valueBinding: Binding(
                                    get: { viewModel.sensitivity },
                                    set: { viewModel.updateSensitivity($0) }
                                ),
                                range: 100...1500,
                                geometry: geometry
                            )
                        }
                        .padding(.horizontal, geometry.size.width * 0.05)
                    }
                    .padding(.vertical, min(geometry.size.width, geometry.size.height) * 0.02)
                }
            }
            .navigationTitle("Hangar")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    HangarView()
}

