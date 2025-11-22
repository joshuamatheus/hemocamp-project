import SwiftUI

struct Maternidade: View {
    
    @EnvironmentObject var userData: UserData
    @State var count2 = 0
    
    @State private var tasks = [Task(name: "Parto normal há 90 dias", isCompleted: false),
                                Task(name: "Parto cesariana há 180 dias", isCompleted: false),
                                Task(name: "Amamentação caso de parto há menos de 12 meses", isCompleted: false)
                                ]

    var body: some View {
        
        VStack (spacing: 0) {
            ZStack {
                Rectangle()
                    .frame(width: UIScreen.main.bounds.width - 32, height: UIScreen.main.bounds.height/20)
                    .foregroundColor(Color("3"))
                HStack {
                    Text("MATERNIDADE")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.leading)
                    Spacer()
                }
            }
            List {
                Section (header: Text("gravidez")) {
                    TaskViewCell(task: $tasks[0])
                    TaskViewCell(task: $tasks[1])
                    TaskViewCell(task: $tasks[2])
                }
            }
        }
        .onChange(of: tasks.filter {$0.isCompleted}.count, perform: {value in
            count2 = tasks.filter {$0.isCompleted}.count
            userData.maternidadeData = Double(count2)
        })
        
    }
}
