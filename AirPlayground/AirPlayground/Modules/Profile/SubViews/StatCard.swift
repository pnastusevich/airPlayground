import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let geometry: GeometryProxy
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.05))
                .foregroundColor(.accentColor)
                .frame(width: min(geometry.size.width, geometry.size.height) * 0.08)
            
            VStack(alignment: .leading, spacing: min(geometry.size.width, geometry.size.height) * 0.008) {
                Text(title)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.025))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.035))
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding(min(geometry.size.width, geometry.size.height) * 0.02)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}
