import Foundation
import LocalAuthentication

enum BiometricError: LocalizedError {
    case notAvailable, failed
    var errorDescription: String? {
        switch self {
        case .notAvailable: return "Biometric authentication not available."
        case .failed: return "Biometric authentication failed."
        }
    }
}

class BiometricAuth {
    static func isAvailable() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    static func authenticate(reason: String) async throws {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw BiometricError.notAvailable
        }
        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, err in
                if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: BiometricError.failed)
                }
            }
        }
    }
}
