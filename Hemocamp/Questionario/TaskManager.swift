import SwiftUI

struct Task: Identifiable {
    var id = UUID()
    var name: String
    var isCompleted: Bool
}


struct TaskViewCell: View {

    @Binding var task: Task

    var body: some View {
        
        HStack {
            Text(task.name)
            Spacer()
            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(Color("3"))
                .onTapGesture {
                    task.isCompleted.toggle()
            }
        }
    }
}
