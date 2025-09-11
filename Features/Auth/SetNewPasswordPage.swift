import SwiftUI

struct SetNewPasswordPage: View {
    @EnvironmentObject var authService: AuthService
    let email: String
    @State private var newPassword = ""
    @State private var errorMessage: String?
    @State private var isLoading = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Set New Password")
                .font(.largeTitle.bold())
                .foregroundColor(brandBlue)
                .frame(maxWidth: .infinity, alignment: .leading)
            RoundedSecureField(text: $newPassword, placeholder: "New Password")
            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: setNewPassword) {
                if isLoading {
                    ProgressView()
                        .frame(height: 54)
                } else {
                    Text("Set Password")
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(brandBlue)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                }
            }
            .disabled(isLoading)
        }
        .frame(maxWidth: 720)
        .padding(.horizontal, 20)
        .dynamicTypeSize(.medium ... .accessibility2)
        .scrollDismissesKeyboard(.immediately)
    }
    
    func setNewPassword() {
        errorMessage = nil
        guard !newPassword.isEmpty else {
            errorMessage = "Password required."
            return
        }
        isLoading = true
        Task {
            do {
                let success = try await authService.resetPassword(email: email, newPassword: newPassword)
                if success {
                    dismiss()
                } else {
                    errorMessage = "Failed to reset password."
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#if DEBUG
struct SetNewPasswordPage_Previews: PreviewProvider {
    static var previews: some View {
        SetNewPasswordPage(email: "preview@example.com")
            .environmentObject(AuthService())
    }
}
#endif
