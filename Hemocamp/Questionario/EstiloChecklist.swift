import SwiftUI

struct Estilo: View {
    
    @EnvironmentObject var userData: UserData
    @State var count1 = 0

    @State private var tasks = [Task(name: "Ingestão de bebida alcoólica há 12 horas", isCompleted: false),
                                Task(name: "Piercing ou brinco há 6 meses", isCompleted: false),
                                Task(name: "Tatuagem ou micropigmentação há 12 meses", isCompleted: false),
                                Task(name: "Retorno de viagem para o exterior há 30 dias", isCompleted: false),
                                Task(name: "Retorno de viagem para alguns estados do Brasil há 12 meses", isCompleted: false)
                                ]
    
    var body: some View {
        
        VStack (spacing: 0) {
            ZStack {
                Rectangle()
                    .frame(width: UIScreen.main.bounds.width - 32, height: UIScreen.main.bounds.height/20)
                    .foregroundColor(Color("3"))
                HStack {
                    Text("ESTILO DE VIDA")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.leading)
                    Spacer()
                }
            }
            List {
                Section (header: Text("bebidas alcoolicas")) {
                    TaskViewCell(task: $tasks[0])
                }
                
                Section (header: Text("piercings e tatuagens")) {
                    TaskViewCell(task: $tasks[1])
                    TaskViewCell(task: $tasks[2])
                }
                
                Section (header: Text("viagens")) {
                    TaskViewCell(task: $tasks[3])
                    TaskViewCell(task: $tasks[4])
                }
                
            }
            .onChange(of: tasks.filter {$0.isCompleted}.count, perform: {value in
                count1 = tasks.filter {$0.isCompleted}.count
                userData.estiloData = Double(count1)
            })
            
        }
        
        
    }
}
