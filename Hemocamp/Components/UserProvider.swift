import CoreData
import SwiftUI

final class UserProvider {
    
    static let shared = UserProvider()
    
    private let persistentContainer: NSPersistentContainer
    
    lazy var viewContext: NSManagedObjectContext = {
        let context = persistentContainer.viewContext
        context.automaticallyMergesChangesFromParent = true
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }()
    
    var newContext: NSManagedObjectContext {
        let context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        context.persistentStoreCoordinator = persistentContainer.persistentStoreCoordinator
        return context
    }
    
    init() {
        persistentContainer = NSPersistentContainer(name: "Hemocamp")
        if EnvironmentValues.isPreview || Thread.current.isRunningXCTest {
            persistentContainer.persistentStoreDescriptions.first?.url = .init(fileURLWithPath: "/dev/null")
        }
        
        let description = persistentContainer.persistentStoreDescriptions.first
        description?.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        
        persistentContainer.loadPersistentStores { _, error in
            if let error {
                fatalError("Erro ao carregar persistent store: \(error)")
            }
            self.persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
            self.persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        }
    }
    
    func exists(_ user: User,
                in context: NSManagedObjectContext) -> User? {
        try? context.existingObject(with: user.objectID) as? User
    }
    
    /*func delete(_ user: User,
                in context: NSManagedObjectContext) throws {
        if let existingUser = exisits(user, in: context) {
            context.delete(existingUser)
            Task(priority: .background) {
                try await context.perform {
                    try context.save()
                }
            }
        }
    }*/
    
    func persist(in context: NSManagedObjectContext) throws {
        if context.hasChanges {
            do {
                try context.save()
                print("Contexto salvo com sucesso")
            } catch {
                print("Erro ao salvar contexto: \(error)")
                context.rollback()
                throw error
            }
        }
    }
    
    func saveContext() {
        do {
            try persist(in: viewContext)
        } catch {
            print("Erro ao salvar contexto principal: \(error)")
        }
    }
    
    func fetchCurrentUser() -> User? {
        let request = NSFetchRequest<User>(entityName: "User")
        request.fetchLimit = 1
        
        do {
            let results = try viewContext.fetch(request)
            return results.first
        } catch {
            print("Erro ao buscar usuário: \(error)")
            return nil
        }
    }
    
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        persistentContainer.performBackgroundTask { context in
            block(context)
        }
    }
}

extension EnvironmentValues {
    static var isPreview: Bool {
        return ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }
}

extension Thread {
    var isRunningXCTest: Bool {
        for key in self.threadDictionary.allKeys {
            guard let keyAsString = key as? String else {
                continue
            }
            
            if keyAsString.split(separator: ".").contains("xctest") {
                return true
            }
        }
        return false
    }
}
