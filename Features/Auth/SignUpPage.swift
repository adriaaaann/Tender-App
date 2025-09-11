import SwiftUI

struct SignUpPage: View {
    @EnvironmentObject var coreDataStack: CoreDataStack
    @EnvironmentObject var authService: AuthService
    @AppStorage("biometricsEnabled") private var biometricsEnabled = false
    @State private var fullName = ""
    @State private var email = ""
    @State private var confirmEmail = ""
    @State private var password = ""
    @State private var role = "Buyer"
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var showBiometricPrompt = false
    @Binding var isAuthenticated: Bool
    @Binding var showBiometricPromptParent: Bool
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Create Account")
                    .font(.largeTitle.bold())
                    .foregroundColor(brandBlue)
                    .frame(maxWidth: .infinity, alignment: .leading)
                RoundedTextField(text: $fullName, placeholder: "Full Name")
                RoundedTextField(text: $email, placeholder: "Email")
                RoundedTextField(text: $confirmEmail, placeholder: "Confirm Email")
                Picker("Role", selection: $role) {
                    Text("Buyer").tag("Buyer")
                    Text("Vendor").tag("Vendor")
                    Text("Both").tag("Both")
                }
                .pickerStyle(.segmented)
                RoundedSecureField(text: $password, placeholder: "Password")
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.system(size: 14, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Button(action: signUp) {
                    if isLoading {
                        ProgressView()
                            .frame(height: 54)
                    } else {
                        Text("Sign Up")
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
        .sheet(isPresented: $showBiometricPrompt) {
            BiometricEnableSheet { enabled in
                biometricsEnabled = enabled
                showBiometricPromptParent = enabled
                if enabled {
                    isAuthenticated = true
                }
            }
        }
    }
    
    func signUp() {
        errorMessage = nil
        guard EmailValidator.isValid(email), email.lowercased() == confirmEmail.lowercased() else {
            errorMessage = "Emails must match and be valid."
            return
        }
        guard !fullName.isEmpty, !password.isEmpty else {
            errorMessage = "All fields required."
            return
        }
        isLoading = true
        let input = AuthService.UserInput(fullName: fullName, email: email, password: password, role: role)
        Task {
            do {
                let success = try await authService.signUp(user: input)
                if success {
                    if BiometricAuth.isAvailable() {
                        showBiometricPrompt = true
                    } else {
                        isAuthenticated = true
                    }
                } else {
                    errorMessage = "Sign up failed."
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

struct BiometricEnableSheet: View {
    var completion: (Bool) -> Void
    @State private var isLoading = false
    @State private var error: String?
    var body: some View {
        VStack(spacing: 24) {
            Text("Enable Face ID/Touch ID?")
                .font(.title.bold())
            if let error = error {
                Text(error)
                    .foregroundColor(.red)
            }
            Button("Enable Biometrics") {
                isLoading = true
                Task {
                    do {
                        try await BiometricAuth.authenticate(reason: "Enable biometrics for quick unlock")
                        completion(true)
                    } catch {
                        self.error = error.localizedDescription
                        completion(false)
                    }
                    isLoading = false
                }
            }
            .disabled(isLoading)
            Button("Not Now") {
                completion(false)
            }
        }
        .padding()
        .frame(maxWidth: 400)
    }
}

#if DEBUG
struct SignUpPage_Previews: PreviewProvider {
    static var previews: some View {
        SignUpPage(isAuthenticated: .constant(false), showBiometricPromptParent: .constant(false))
            .environmentObject(CoreDataStack())
            .environmentObject(AuthService())
    }
}
#endif
