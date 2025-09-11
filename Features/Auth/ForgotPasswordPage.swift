import SwiftUI

struct ForgotPasswordPage: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var errorMessage: String?
    @State private var showSetNewPassword = false
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Forgot Password")
                .font(.largeTitle.bold())
                .foregroundColor(brandBlue)
                .frame(maxWidth: .infinity, alignment: .leading)
            RoundedTextField(text: $email, placeholder: "Email")
            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: checkEmail) {
                if isLoading {
                    ProgressView()
                        .frame(height: 54)
                } else {
                    Text("Next")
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
        .sheet(isPresented: $showSetNewPassword) {
            SetNewPasswordPage(email: email)
        }
    }
    
    func checkEmail() {
        errorMessage = nil
        guard EmailValidator.isValid(email) else {
            errorMessage = "Invalid email format."
            return
        }
        isLoading = true
        Task {
            do {
                let exists = try await authService.userExists(email: email)
                if exists {
                    showSetNewPassword = true
                } else {
                    errorMessage = "No account found for this email."
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#if DEBUG
struct ForgotPasswordPage_Previews: PreviewProvider {
    static var previews: some View {
        ForgotPasswordPage()
            .environmentObject(AuthService())
    }
}
#endif
