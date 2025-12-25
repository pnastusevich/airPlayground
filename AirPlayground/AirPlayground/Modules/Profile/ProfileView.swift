

import SwiftUI
import PhotosUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showImagePicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.04) {
                        VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.02) {
                            ProfileAvatarView(
                                avatarImage: viewModel.profile.avatarImage,
                                onTap: { showImagePicker = true },
                                geometry: geometry
                            )
                            
                            TextField("Pilot Name", text: $viewModel.profile.pilotName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .padding(.horizontal, geometry.size.width * 0.05)
                                .onChange(of: viewModel.profile.pilotName) { oldValue, newValue in
                                    viewModel.updateName(newValue)
                                }
                        }
                        .padding(.top, min(geometry.size.width, geometry.size.height) * 0.02)
                        .confirmationDialog("Select Source", isPresented: $showImagePicker, titleVisibility: .visible) {
                            Button("Camera") {
                                Task {
                                    await viewModel.openCamera()
                                }
                            }
                            Button("Photo Library") {
                                Task {
                                    await viewModel.openPhotoLibrary()
                                }
                            }
                            Button("Cancel", role: .cancel) {}
                        }
                        .photosPicker(isPresented: $viewModel.showPhotoLibraryPicker, selection: $selectedPhotoItem, matching: .images)
                        .onChange(of: selectedPhotoItem) { oldValue, newValue in
                            Task {
                                if let newValue = newValue {
                                    await viewModel.loadPhoto(from: newValue)
                                }
                            }
                        }
                        .sheet(isPresented: $viewModel.showCameraPicker) {
                            ImagePicker(selectedImage: Binding(
                                get: { viewModel.profile.avatarImage },
                                set: { viewModel.profile.updateAvatar($0) }
                            ), sourceType: .camera)
                        }
                        .alert("No Access", isPresented: $viewModel.showPermissionAlert) {
                            Button("OK", role: .cancel) {}
                        } message: {
                            Text(viewModel.permissionMessage)
                        }
                        
                        VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.03) {
                            StatCard(
                                title: "Total Flight Time",
                                value: viewModel.formatTime(viewModel.totalFlightTime),
                                icon: "clock",
                                geometry: geometry
                            )
                            
                            StatCard(
                                title: "Best Score",
                                value: "\(viewModel.bestScore) points",
                                icon: "star",
                                geometry: geometry
                            )
                        }
                        .padding(.horizontal, geometry.size.width * 0.05)
                        
                        Button(action: {
                            viewModel.resetProgress()
                        }) {
                            Text("Reset Progress")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.vertical, min(geometry.size.width, geometry.size.height) * 0.02)
                                .frame(maxWidth: .infinity)
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal, geometry.size.width * 0.05)
                        .padding(.bottom, min(geometry.size.width, geometry.size.height) * 0.02)
                    }
                    .padding(.vertical, min(geometry.size.width, geometry.size.height) * 0.02)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

