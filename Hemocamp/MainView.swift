import SwiftUI
import CoreData

struct MainView: View {
    
    @ObservedObject var viewModel: CardViewModel
    @EnvironmentObject var userData: UserData
    
    var body: some View {
        TabView {
            HomeView(cardView: viewModel)
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            DoarView(cardView: viewModel)
                .tabItem {
                    Label("Doar", systemImage: "drop")
                }
                .environmentObject(userData)
                
            Group {
                if viewModel.user.nome == nil || viewModel.user.nome?.isEmpty == true {
                    NoCardView(viewModel: viewModel)
                } else {
                    CardView(viewModel: viewModel)
                        .onAppear {
                            viewModel.recarregarDadosDoUsuario()
                        }
                }
            }
            .tabItem {
                Label("Card", systemImage: "creditcard")
            }
        }
    }
}

#Preview {
    MainView(viewModel: CardViewModel())
        .environmentObject(UserData())
        .environment(\.managedObjectContext, UserProvider.shared.viewContext)
}

