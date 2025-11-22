import SwiftUI

struct Saude: View {
    
    @EnvironmentObject var userData: UserData
    @State var count3 = 0
    
    @State private var tasks = [Task(name: "Recuperado de Febre Amarela há 6 meses", isCompleted: false),
                                Task(name: "Recuperado completamente de Coronavírus há 10 dias", isCompleted: false),
                                Task(name: "Situações com maiores riscos de contrair DSTs em 6 meses", isCompleted: false),
                                Task(name: "Vacinas de Gripe e algumas especificas de Coronavírus há 48 horas", isCompleted: false),
                                Task(name: "Vacinas especificas de Coronavírus há 7 dias", isCompleted: false)
                                ]

    var body: some View {
        
        VStack (spacing: 0) {
            ZStack {
                Rectangle()
                    .frame(width: UIScreen.main.bounds.width - 32, height: UIScreen.main.bounds.height/20)
                    .foregroundColor(Color("3"))
                HStack {
                    Text("SAÚDE")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.leading)
                    Spacer()
                }
            }
            List {
                Section (header: Text("doenças")) {
                    TaskViewCell(task: $tasks[0])
                    TaskViewCell(task: $tasks[1])
                    TaskViewCell(task: $tasks[2])
                }
                Section (header: Text("vacinas")) {
                    TaskViewCell(task: $tasks[3])
                    TaskViewCell(task: $tasks[4])
                }
            }
        }
        .onChange(of: tasks.filter {$0.isCompleted}.count, perform: {value in
            count3 = tasks.filter {$0.isCompleted}.count
            userData.saudeData = Double(count3)
        })
        
    }
}
