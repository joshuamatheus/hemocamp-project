//
//  User.swift
//  Hemocamp
//
//  Created by Joshua on 29/08/23.


import Foundation
import CoreData

final class User: NSManagedObject, Identifiable {
    @NSManaged var nome: String?
    @NSManaged var doador: String?
    @NSManaged var dataDoacao: String?
    @NSManaged var dataProximaDoacao: String?
    
    let context = CardViewProvider.shared.viewContext
    let provider = CardViewProvider()
    
    override func awakeFromInsert() {
        super.awakeFromInsert()
        
        setPrimitiveValue("Fulano", forKey: "nome")
        setPrimitiveValue("00000-00", forKey: "doador")
        setPrimitiveValue("00/00/0000", forKey: "dataDoacao")
        setPrimitiveValue("00/00/0000", forKey: "dataProximaDoacao")
    }
    
}

extension User{
    private static var userFetchRequest: NSFetchRequest<User> {
        NSFetchRequest(entityName: "User")
    }
    
    static func all() -> NSFetchRequest<User> {
        let request: NSFetchRequest<User> = userFetchRequest
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \User.nome, ascending: true)
        ]
        return request
    }
}

extension User {
    
    @discardableResult
    static func makePreview(count: Int, in context: NSManagedObjectContext) -> [User] {
        var users = [User]()
        for i in 0..<count {
            let user = User(context: context)
            user.nome = "nome: \(i)"
            user.doador = "doador: \(i)"
            user.dataDoacao = "data doacao: \(i)"
            user.dataProximaDoacao = "data proxima doacao: \(i)"
            users.append(user)
        }
        return users
    }
    
    static func preview(context: NSManagedObjectContext = CardViewProvider.shared.viewContext) -> User {
        return makePreview(count: 1, in: context)[0]
    }
    
    static func empty(context: NSManagedObjectContext = CardViewProvider.shared.viewContext) -> User {
        return User(context: context)
    }
}
