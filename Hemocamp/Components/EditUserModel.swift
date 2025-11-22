import Foundation
import CoreData

final class EditUserModel: ObservableObject {
    
    @Published var user: User
    let isNew: Bool
    private let provider: UserProvider
    private let context: NSManagedObjectContext
    
    init(provider: UserProvider, user: User? = nil) {
        self.provider = provider
        self.context = provider.newContext
        if let user,
           let existingUserCopy = provider.exists(user,
                                                   in: context) {
            self.user = existingUserCopy
            self.isNew = false
        } else {
            self.user = User(context: self.context)
            self.isNew = true
        }
    }
    
    func save() throws {
        try provider.persist(in: context)
    }
}
