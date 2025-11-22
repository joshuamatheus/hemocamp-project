//
//  CardView.swift
//  Hemocamp
//
//  Created by Joshua on 29/08/23.
//

import SwiftUI

struct CardView: View {
    @ObservedObject var viewModel: CardViewModel
    @FetchRequest(fetchRequest: User.all()) private var users: FetchedResults<User>
    @State private var imageOffset: CGFloat = 0
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            List{
                if let lastUser = users.last{
                    VStack(alignment: .leading, spacing: 5) {
                        Spacer()
                        HStack {
                            Text("Hemocamp")
                                .font(.title)
                                .bold()
                                .foregroundColor(Color("3"))
                                .padding(EdgeInsets(top: 5, leading: 10, bottom: 0, trailing: 5))
                                
                            Spacer()
                            Image("iconCard")
                                .resizable()
                                .frame(width: 25, height: 32)
                                .padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 20))
                        }
                        Spacer()
                        Text("Nome: \(lastUser.nome ?? "John Doe")")
                            .font(.body)
                            .foregroundColor(.black)
                            .padding(EdgeInsets(top: 5, leading: 10, bottom: 0, trailing: 5))
                            .lineLimit(2)
                        Text("Doador: \(lastUser.doador ?? "000000")")
                            .font(.body)
                            .foregroundColor(.black)
                            .padding(EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10))
                        Text("Data da Doação: \(lastUser.dataDoacao ?? "00/00/0000")")
                            .font(.body)
                            .foregroundColor(.black)
                            .padding(EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10))
                        Text("Data da Próxima Doação: \(lastUser.dataProximaDoacao ?? "00/00/0000")")
                            .font(.body)
                            .foregroundColor(.black)
                            .padding(EdgeInsets(top: 0, leading: 10, bottom: 10, trailing: 10))
                        Spacer()
                    }
                    .frame(maxWidth: UIScreen.main.bounds.width - 32)
                    .background(Color.white)
                    .cornerRadius(10)
                    .scaledToFill()
                    .navigationTitle("Cartão do doador")
                    .navigationBarItems(trailing: Button(action: {
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let window = windowScene.windows.first {
                            window.rootViewController?.present(viewModel.getDocumentCameraViewController(), animated: true, completion: nil)
                        }
                    }, label: {
                        Label("", systemImage: "plus.circle.fill")
                    })
                    )
                }
            }
            .onAppear(perform: handleViewModelError)
            .alert(isPresented: $showErrorAlert) {
                Alert(title: Text("Alerta").font(.title), message: Text(errorMessage), dismissButton: .default(Text("OK")))
                        }
        }
    }
    private func handleViewModelError(){
        if let error = viewModel.errorMessage {
            showErrorAlert(message: error)
        }
        
    }
    
    private func showErrorAlert(message: String) {
        errorMessage = message
        if viewModel.alertShown == false{
            showErrorAlert = true
            viewModel.alertShown = true
        }
    }
}

#Preview {
    CardView(viewModel: CardViewModel())
}
