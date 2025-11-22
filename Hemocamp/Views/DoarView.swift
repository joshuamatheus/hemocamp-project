import SwiftUI

struct DoarView: View {
    @ObservedObject var cardView: CardViewModel
    @EnvironmentObject var userData: UserData
    @State private var showInfoPre = false
    @State private var showInfoPos = false
    
    var body: some View {
        NavigationView{
            List{
                Section(header: Text("GRÁFICO DE ELEGIBILIDADE"), footer: Text("Este gráfico mostra a porcentagem de pré-requisitos para a doação de sangue atingidos pelo usuário e o feedback do mesmo no momento da última resposta do formulário.")){
                    GraphView()
                        .environmentObject(userData)
                }
                
                Section(header: Text("MINHAS DOAÇÕES"), footer: Text("Últimas doações cadastradas pelo usuário na área de escanear as carteirinhas.")){
                    MyDonationsView(cardView: cardView)
                }
                
                Section(footer: Text("Locais de coleta de todos os hemocentros do grupo Hospital das Clínicas da Unicamp.")){
                    LocalizationView()
                }
                
                Section(){
                    Button(action: {
                        showInfoPre = true
                    }) {
                        HStack{
                            Image(systemName: "info.circle")
                                .foregroundColor(Color.primary)
                            Text("Pré doação")
                                .foregroundColor(Color.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(Color.secondary)
                        }
                    }
                    .sheet(isPresented: $showInfoPre){
                        InfoPre()
                            .navigationBarBackButtonHidden(true)
                    }
                }
                
                Section(){
                    Button(action: {
                        showInfoPos = true
                    }) {
                        HStack{
                            Image(systemName: "info.circle")
                                .foregroundColor(Color.primary)
                            Text("Pós doação")
                                .foregroundColor(Color.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(Color.secondary)
                        }
                    }
                    .sheet(isPresented: $showInfoPos){
                        InfoPos()
                            .navigationBarBackButtonHidden(true)
                    }
                }
            }
            .navigationTitle("Doar")
        }
    }
}

#Preview{
    DoarView(cardView: CardViewModel())
}
