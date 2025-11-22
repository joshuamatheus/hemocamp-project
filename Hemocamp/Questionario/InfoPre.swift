import SwiftUI

struct Info: Hashable {
    let title: String
    let message: String
}

class Infos {
    var pre = [Info]()
    var pos = [Info]()
    
    init() {
        pre = [
            Info(title: "ALIMENTAÇÃO", message: "Evite alimentos gordurosos nas 3 horas que antecedem a doação. Caso resolva doar após o almoço, aguardar no mínimo duas horas. No caso de bebidas alcoolicas, evitar o uso nas 12 horas antecedentes."),
            
               Info(title: "RESFRIADOS", message: "No caso de gripes e resfriados, aguarde uma semana para poder doar sangue!"),
            
               Info(title: "SONO", message: "Durma pelo menos 6h nas ultimas 24 horas."),
            
               Info(title: "DOCUMENTOS", message: "Levar documento de identidade original com foto recente, que permita sua identificação.")
        ]
        
        pos = [Info(title: "REPOUSO", message: "Permaneça no mínimo 15 minutos sentado no banco após a doação."),
               
               Info(title: "ALIMENTAÇÃO", message: "Coma e beba o lanche oferecido."),
               
               Info(title: "ESFORÇO FISICO", message: "Evite subidas pesadas e exercícios físicos extenuantes por 12 horas. Esta conduta previne sangramentos e ajuda na cicatrização do local onde a agulha foi colocada. Também permite que seu corpo se ajuste à perda de volume ocorrida na doação."),
               
               Info(title: "CURATIVO", message: "Mantenha o curativo no local da agulha por, no mínimo, 4 horas. Se você notar que o local voltou a sangrar, aplique uma pressão sobre o local por 2-5 minutos e então troque a curativo, mantendo-o por mais 4 horas.")
        ]
    }
}

struct InfoPre: View {
    
    @State private var pre = Infos().pre
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    
    var body: some View {
        ZStack {
            Image("backgroundInfo")
                .ignoresSafeArea()
            VStack (spacing: 32) {
                TabView {
                    ForEach(pre, id: \.self) {info in
                        VStack (spacing: 16) {
                            HStack {
                                Text(info.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            HStack {
                                Text(info.message)
                                    .font(.body)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                        }.padding()
                        
                    }
                }
                .tabViewStyle(PageTabViewStyle())
                .frame(height: UIScreen.main.bounds.height/3)
                
                Button {
                    presentationMode.self.wrappedValue.dismiss()
                } label: {
                    Text("Entendi")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding()
                .frame(height: UIScreen.main.bounds.height/20)

            }
                
        } .padding()
            .onAppear{
                setupAppearance2()
            }
        
    }
}

struct InfoPos: View {
    
    @State private var pos = Infos().pos
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    
    var body: some View {
        ZStack {
            Image("backgroundInfo")
                .ignoresSafeArea()
                
            VStack (spacing: 32) {
                TabView {
                    ForEach(pos, id: \.self) {info in
                        VStack (spacing: 16) {
                            HStack {
                                Text(info.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            HStack {
                                Text(info.message)
                                    .font(.body)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                        }.padding()
                        
                    }
                }
                .tabViewStyle(PageTabViewStyle())
                .frame(height: UIScreen.main.bounds.height/3)
                
                Button {
                    presentationMode.self.wrappedValue.dismiss()
                } label: {
                    Text("Entendi")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding()
                .frame(height: UIScreen.main.bounds.height/20)

            }
                
        } .padding()
            .onAppear{
                setupAppearance2()
            }
        
    }
}


func setupAppearance2() {
    UIPageControl.appearance().currentPageIndicatorTintColor = UIColor(.white)
    UIPageControl.appearance().pageIndicatorTintColor = UIColor.black.withAlphaComponent(0.2)
  }

