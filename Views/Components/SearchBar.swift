import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    var placeholder: String = "Поиск города..."
    var onCommit: (() -> Void)?
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField(placeholder, text: $text, onCommit: {
                onCommit?()
            })
            .foregroundColor(.white)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}
