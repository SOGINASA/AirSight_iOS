import SwiftUI

struct CustomButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var style: ButtonStyleType = .primary
    
    enum ButtonStyleType {
        case primary
        case secondary
        case danger
        case success
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(backgroundColor)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
    }
    
    var backgroundColor: Color {
        switch style {
        case .primary:
            return Color.blue
        case .secondary:
            return Color.gray
        case .danger:
            return Color.red
        case .success:
            return Color.green
        }
    }
}
