import SwiftUI

@main
struct TenderAppApp: App {
    @AppStorage("biometricsEnabled") private var biometricsEnabled = false
    @StateObject private var coreDataStack = CoreDataStack()
    @StateObject private var authService = AuthService()
    @State private var isAuthenticated = false
    @State private var showSignIn = true
    @State private var showBiometricPrompt = false
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                Group {
                    if isAuthenticated {
                        DashboardPlaceholderView()
                    } else {
                        SignInPage(isAuthenticated: $isAuthenticated, showBiometricPrompt: $showBiometricPrompt)
                    }
                }
                .environmentObject(coreDataStack)
                .environmentObject(authService)
                .onAppear {
                    if biometricsEnabled && BiometricAuth.isAvailable() {
                        showBiometricPrompt = true
                    }
                }
            }
        }
    }
}
