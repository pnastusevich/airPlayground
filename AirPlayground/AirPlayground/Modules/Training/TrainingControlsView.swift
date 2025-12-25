

import SwiftUI

struct TrainingControlsView: View {
    let isFlying: Bool
    let speed: CGFloat
    let isGravityEnabled: Bool
    let onStartStop: () -> Void
    let onReset: () -> Void
    let onSpeedChange: (CGFloat) -> Void
    let onGravityToggle: (Bool) -> Void
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: min(geometry.size.width, geometry.size.height) * 0.03) {
            HStack(spacing: min(geometry.size.width, geometry.size.height) * 0.03) {
                Button(action: onStartStop) {
                    Text(isFlying ? "Stop" : "Start")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(isFlying ? Color.red : Color.green)
                        .cornerRadius(10)
                }
                
                Button(action: onReset) {
                    Text("Reset")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.orange)
                        .cornerRadius(10)
                }
            }
            
            VStack(alignment: .leading, spacing: min(geometry.size.width, geometry.size.height) * 0.008) {
                Text("Speed: \(Int(speed * 100))%")
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                Slider(value: Binding(
                    get: { speed },
                    set: { onSpeedChange($0) }
                ), in: 0.0...2.0)
            }
            .padding(.horizontal, geometry.size.width * 0.05)
            
            Toggle("Gravity", isOn: Binding(
                get: { isGravityEnabled },
                set: { onGravityToggle($0) }
            ))
            .padding(.horizontal, geometry.size.width * 0.05)
        }
        .padding(min(geometry.size.width, geometry.size.height) * 0.02)
        .background(Color(.systemBackground))
    }
}


