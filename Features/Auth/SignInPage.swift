import SwiftUI

struct SignInPage: View {
    @EnvironmentObject var coreDataStack: CoreDataStack
    @EnvironmentObject var authService: AuthService
    @AppStorage("biometricsEnabled") private var biometricsEnabled = false
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var showForgotPassword = false
    @State private var showBiometricButton = false
    @Binding var isAuthenticated: Bool
    @Binding var showBiometricPrompt: Bool
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Sign In")
                    .font(.largeTitle.bold())
                    .foregroundColor(brandBlue)
                    .frame(maxWidth: .infinity, alignment: .leading)
                RoundedTextField(text: $email, placeholder: "Email")
                RoundedSecureField(text: $password, placeholder: "Password")
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.system(size: 14, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Button(action: signIn) {
                    if isLoading {
                        ProgressView()
                            .frame(height: 54)
                    } else {
                        Text("Sign In")
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .background(brandBlue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                }
                .disabled(isLoading)
                Button("Forgot Password?") {
                    showForgotPassword = true
                }
                .sheet(isPresented: $showForgotPassword) {
                    ForgotPasswordPage()
                }
                if showBiometricButton {
                    Button("Unlock with Face ID/Touch ID") {
                        biometricUnlock()
                    }
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(Color(.secondarySystemBackground))
                    .foregroundColor(brandBlue)
                    .cornerRadius(16)
                }
            }
            .frame(maxWidth: 720)
            .padding(.horizontal, 20)
            .dynamicTypeSize(.medium ... .accessibility2)
            .scrollDismissesKeyboard(.immediately)
        }
        .onAppear {
            showBiometricButton = biometricsEnabled && BiometricAuth.isAvailable()
            if showBiometricPrompt {
                biometricUnlock()
            }
        }
    }
    
    func signIn() {
        errorMessage = nil
        guard EmailValidator.isValid(email) else {
            errorMessage = "Invalid email format."
            return
        }
        isLoading = true
        Task {
            do {
                let success = try await authService.signIn(email: email, password: password)
                if success {
                    isAuthenticated = true
                } else {
                    errorMessage = "Incorrect email or password."
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
    
    func biometricUnlock() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await BiometricAuth.authenticate(reason: "Unlock Tender App")
                isAuthenticated = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#if DEBUG
struct SignInPage_Previews: PreviewProvider {
    static var previews: some View {
        SignInPage(isAuthenticated: .constant(false), showBiometricPrompt: .constant(false))
            .environmentObject(CoreDataStack())
            .environmentObject(AuthService())
    }
}
#endif
