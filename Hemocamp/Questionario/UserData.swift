import SwiftUI
import CoreData

class UserData: ObservableObject {
    @Published var estiloData: Double = 0.0
    @Published var saudeData: Double = 0.0
    @Published var maternidadeData: Double = 0.0
    @Published var definitivoData: Double = 0.0
}
