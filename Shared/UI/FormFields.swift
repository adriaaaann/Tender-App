import SwiftUI

let brandBlue = Color(red: 0.02, green: 0.29, blue: 0.76)

struct FieldLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RoundedTextField: View {
    @Binding var text: String
    var placeholder: String
    var body: some View {
        TextField(placeholder, text: $text)
            .padding()
            .frame(height: 54)
            .background(Color(.secondarySystemBackground))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.gray.opacity(0.25), lineWidth: 1))
            .cornerRadius(16)
            .font(.body)
    }
}

struct RoundedSecureField: View {
    @Binding var text: String
    var placeholder: String
    var body: some View {
        SecureField(placeholder, text: $text)
            .padding()
            .frame(height: 54)
            .background(Color(.secondarySystemBackground))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.gray.opacity(0.25), lineWidth: 1))
            .cornerRadius(16)
            .font(.body)
    }
}
