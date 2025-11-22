import SwiftUI

struct MyDonationsView: View {
    
    @ObservedObject var cardView: CardViewModel
    @FetchRequest(fetchRequest: User.all()) private var users: FetchedResults<User>
    
    var body: some View {
        VStack(spacing: 8) {
            
            if cardView.doacoes.isEmpty {
                Text("Nenhuma doação foi cadastrada.")
                    .padding()
            } else {
                ForEach(0..<cardView.doacoes.count, id: \.self) { index in
                    let doacao = cardView.doacoes[index]
                    
                    VStack(spacing: 0) {
                        HStack {
                            Image(systemName: "drop.fill")
                                .foregroundColor(.red)
                            Text(doacao)
                                .font(.body)
                            Spacer()
                        }
                        .padding()
                        
                        if index < cardView.doacoes.count - 1 {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .task {
            carregarDados()
        }
    }
    
    private func carregarDados() {
        DispatchQueue.global(qos: .userInitiated).async {
            let doacoesCalculadas = calcularDoacoes()
            
            DispatchQueue.main.async {
                cardView.doacoes = doacoesCalculadas
            }
        }
    }

    private func calcularDoacoes() -> [String] {
        guard let user = users.first else { return [] }
        
        var result: [String] = []
        
        if let dataDoacao = user.dataDoacao, !dataDoacao.isEmpty {
            result.append(dataDoacao)
        }
        
        return result.sorted(by: >)
    }
}

#Preview{
    MyDonationsView(cardView: CardViewModel())
}
