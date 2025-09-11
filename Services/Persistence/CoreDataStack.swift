import Foundation
import CoreData

class CoreDataStack: ObservableObject {
    let container: NSPersistentContainer
    var context: NSManagedObjectContext { container.viewContext }
    
    init() {
        let model = NSManagedObjectModel()
        let userEntity = NSEntityDescription()
        userEntity.name = "UserEntity"
        userEntity.managedObjectClassName = NSStringFromClass(UserEntity.self)
        
        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false
        idAttr.isIndexed = true
        
        let fullNameAttr = NSAttributeDescription()
        fullNameAttr.name = "fullName"
        fullNameAttr.attributeType = .stringAttributeType
        fullNameAttr.isOptional = false
        
        let emailAttr = NSAttributeDescription()
        emailAttr.name = "email"
        emailAttr.attributeType = .stringAttributeType
        emailAttr.isOptional = false
        emailAttr.isIndexed = true
        
        let roleAttr = NSAttributeDescription()
        roleAttr.name = "role"
        roleAttr.attributeType = .stringAttributeType
        roleAttr.isOptional = false
        
        let createdAtAttr = NSAttributeDescription()
        createdAtAttr.name = "createdAt"
        createdAtAttr.attributeType = .dateAttributeType
        createdAtAttr.isOptional = false
        
        userEntity.properties = [idAttr, fullNameAttr, emailAttr, roleAttr, createdAtAttr]
        model.entities = [userEntity]
        
        container = NSPersistentContainer(name: "TenderAppModel", managedObjectModel: model)
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data failed: \(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Core Data save error: \(error)")
            }
        }
    }
}

@objc(UserEntity)
class UserEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var fullName: String
    @NSManaged var email: String
    @NSManaged var role: String
    @NSManaged var createdAt: Date
}
