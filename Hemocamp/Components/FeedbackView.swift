//
//  FeedbackView.swift
//  Hemocamp
//
//  Created by Caio Lopes on 01/09/23.
//

import SwiftUI

struct FeedbackView: View {
    @State private var isTemporaryExpanded = false
    @State private var isPermanentExpanded = false
    @State private var hasFeedback: Bool = true
    @State private var feedbackTemporary: [String] = ["Impeditivo 1", "Impeditivo 2", "Impeditivo 3"]
    @State private var feedbackPermanent: [String] = ["Impeditivo 1"]
    
    var body: some View {
                VStack(alignment: .center){
                    if hasFeedback{
                        
                        Section(header: HStack {
                            Text("Impeditivos temporários")
                            Spacer()
                            Image(systemName: isTemporaryExpanded ? "chevron.down" : "chevron.right")
                        }
                        .onTapGesture {
                            self.isTemporaryExpanded.toggle()
                        }) {
                            if isTemporaryExpanded {
                                ForEach(feedbackTemporary, id: \.self) { feedback in
                                    Spacer()
                                    Text("- \(feedback)")
                                        
                                    
                                }

                            }
                        }
            
                        Divider()
                        
                        Section(header: HStack {
                            Text("Impeditivos permanentes")
                            Spacer()
                            Image(systemName: isPermanentExpanded ? "chevron.down" : "chevron.right")
                        }
                        .onTapGesture {
                            self.isPermanentExpanded.toggle()
                        }) {
                            if isPermanentExpanded {
                                ForEach(feedbackPermanent, id: \.self) { feedback in
                                    Text(feedback)
                                }
                            }
                        }
                        .animation(.easeInOut, value: isPermanentExpanded)
                    
                    }else{
                        Text("O questionário ainda não foi respondido. Responda o questionário para poder receber um feedback da sua elegibilidade quanto a doação de sangue.")
                            .font(.body)
                    }
            }

    }
}

struct FeedbackView_Previews: PreviewProvider {
    static var previews: some View {
        FeedbackView()
    }
}
