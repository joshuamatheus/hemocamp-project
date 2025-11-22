import SwiftUI

struct Definitivo: View {
    
    @EnvironmentObject var userData: UserData
    @State var count4 = 0
    @State private var tasks = [Task(name: "Hepatite após os 11 anos de idade", isCompleted: false),
                                Task(name: "Doenças infecciosas transmissíveis pelo sangue", isCompleted: false),
                                Task(name: "Já teve malária", isCompleted: false),
                                Task(name: "Doença de Parkinson", isCompleted: false),
                                ]

    var body: some View {
        
        VStack (spacing: 0) {
            ZStack {
                Rectangle()
                    .frame(width: UIScreen.main.bounds.width - 32, height: UIScreen.main.bounds.height/20)
                    .foregroundColor(Color("3"))
                HStack {
                    Text("DEFINITIVOS")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.leading)
                    Spacer()
                }
            }
            List {
                Section (header: Text("definitivos")) {
                    TaskViewCell(task: $tasks[0])
                    TaskViewCell(task: $tasks[1])
                    TaskViewCell(task: $tasks[2])
                    TaskViewCell(task: $tasks[3])
                }
            }
        }
        .onChange(of: tasks.filter {$0.isCompleted}.count, perform: {value in
            count4 = tasks.filter {$0.isCompleted}.count
            userData.definitivoData = Double(count4)
        })
        
    }
}
