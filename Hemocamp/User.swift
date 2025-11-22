//
//  User.swift
//  Hemocamp
//
//  Created by Joshua on 29/08/23.
//


import Foundation
import CoreData

final class User: NSManagedObject, Identifiable {
    @NSManaged var nome: String?
    @NSManaged var doador: String?
    @NSManaged var dataDoacao: String?
    @NSManaged var dataProximaDoacao: String?
    @NSManaged var pontos: Int
    
    let context = UserProvider.shared.viewContext
    let provider = UserProvider()
    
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
    
    @NSManaged var historicoDoacoes: NSObject?
    @NSManaged var imagem: Data?
    
    static func fetchAll() -> NSFetchRequest<User> {
        let request = NSFetchRequest<User>(entityName: "User")
        request.sortDescriptors = []
        return request
    }
    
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
    
    static func preview(context: NSManagedObjectContext = UserProvider.shared.viewContext) -> User {
        return makePreview(count: 1, in: context)[0]
    }
    
    static func empty(context: NSManagedObjectContext = UserProvider.shared.viewContext) -> User {
        return User(context: context)
    }
}
