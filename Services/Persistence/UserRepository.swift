import Foundation
import CoreData

struct User {
    let id: UUID
    let fullName: String
    let email: String
    let role: String
    let createdAt: Date
}

class UserRepository {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func create(fullName: String, email: String, role: String) throws -> User {
        let lowercasedEmail = email.lowercased()
        if try exists(email: lowercasedEmail) {
            throw NSError(domain: "UserRepository", code: 1, userInfo: [NSLocalizedDescriptionKey: "Email already exists."])
        }
        let entity = NSEntityDescription.insertNewObject(forEntityName: "UserEntity", into: context) as! UserEntity
        entity.id = UUID()
        entity.fullName = fullName
        entity.email = lowercasedEmail
        entity.role = role
        entity.createdAt = Date()
        try context.save()
        return User(id: entity.id, fullName: entity.fullName, email: entity.email, role: entity.role, createdAt: entity.createdAt)
    }
    
    func exists(email: String) throws -> Bool {
        let lowercasedEmail = email.lowercased()
        let request = NSFetchRequest<UserEntity>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "email ==[c] %@", lowercasedEmail)
        request.fetchLimit = 1
        let count = try context.count(for: request)
        return count > 0
    }
    
    func findByEmail(_ email: String) throws -> User? {
        let lowercasedEmail = email.lowercased()
        let request = NSFetchRequest<UserEntity>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "email ==[c] %@", lowercasedEmail)
        request.fetchLimit = 1
        let results = try context.fetch(request)
        guard let entity = results.first else { return nil }
        return User(id: entity.id, fullName: entity.fullName, email: entity.email, role: entity.role, createdAt: entity.createdAt)
    }
}
