import Foundation
import Combine

class AuthService: ObservableObject {
    struct UserInput {
        let fullName: String
        let email: String
        let password: String
        let role: String
    }
    
    @Published var currentUser: User?
    private var userRepo: UserRepository?
    private var context: NSManagedObjectContext? {
        didSet {
            if let ctx = context {
                userRepo = UserRepository(context: ctx)
            }
        }
    }
    
    func setContext(_ ctx: NSManagedObjectContext) {
        self.context = ctx
    }
    
    func signUp(user: UserInput) async throws -> Bool {
        guard let repo = userRepo else { return false }
        let newUser = try repo.create(fullName: user.fullName, email: user.email, role: user.role)
        let hash = Data(user.password.utf8)
        KeychainHelper.save(hash, account: newUser.email)
        currentUser = newUser
        return true
    }
    
    func signIn(email: String, password: String) async throws -> Bool {
        guard let repo = userRepo else { return false }
        guard let user = try repo.findByEmail(email) else { return false }
        let hash = Data(password.utf8)
        if let storedHash = KeychainHelper.load(account: user.email), storedHash == hash {
            currentUser = user
            return true
        }
        return false
    }
    
    func resetPassword(email: String, newPassword: String) async throws -> Bool {
        guard let repo = userRepo else { return false }
        guard try repo.exists(email: email) else { return false }
        let hash = Data(newPassword.utf8)
        KeychainHelper.save(hash, account: email.lowercased())
        return true
    }
    
    func userExists(email: String) async throws -> Bool {
        guard let repo = userRepo else { return false }
        return try repo.exists(email: email)
    }
}
