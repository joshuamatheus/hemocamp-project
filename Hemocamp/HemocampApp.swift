import SwiftUI
import CoreData

@main
struct HemocampApp: App {
    let context = UserProvider.shared.viewContext
    @StateObject private var cardViewModel = CardViewModel()
    @StateObject private var userData = UserData()
    
    var body: some Scene {
        WindowGroup {
            MainView(viewModel: cardViewModel)
                .environment(\.managedObjectContext, context)
                .environmentObject(userData)
        }
    }
}
