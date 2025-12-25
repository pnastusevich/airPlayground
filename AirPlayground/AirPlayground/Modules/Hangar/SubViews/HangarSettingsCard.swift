

import SwiftUI

struct HangarSettingsCard: View {
    let title: String
    let value: String
    let valueBinding: Binding<CGFloat>
    let range: ClosedRange<CGFloat>
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(alignment: .leading, spacing: min(geometry.size.width, geometry.size.height) * 0.015) {
            Text("\(title): \(value)")
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                .fontWeight(.medium)
            Slider(value: valueBinding, in: range)
        }
        .padding(min(geometry.size.width, geometry.size.height) * 0.02)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct HangarColorCard: View {
    let geometry: GeometryProxy
    let colorBinding: Binding<Color>
    let onColorChange: (Color) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: min(geometry.size.width, geometry.size.height) * 0.015) {
            Text("Plane Color")
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                .fontWeight(.medium)
            ColorPicker("Select Color", selection: colorBinding)
                .labelsHidden()
        }
        .padding(min(geometry.size.width, geometry.size.height) * 0.02)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}


