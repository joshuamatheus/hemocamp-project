import SwiftUI
import Foundation
import Combine
import UIKit

struct CalendarioView: View {
    @ObservedObject var cardView: CardViewModel
    
    @FetchRequest(fetchRequest: User.all()) private var users: FetchedResults<User>
    
    @State private var days: Int = 0
    @State private var isEligibleToDonate: Bool = false
    @State private var timer: Timer.TimerPublisher = Timer.publish(every: 86400, on: .main, in: .common)
    @State private var cancellable: AnyCancellable? = nil
    
    private var ultimaDataDoacao: String? {
        guard let user = users.first, let dataDoacao = user.dataDoacao, !dataDoacao.isEmpty else {
            return nil
        }
        return dataDoacao
    }
    
    private func calculateDaysToNextDonation() -> Int {
        guard let dataUltimaDoacao = ultimaDataDoacao else {
            isEligibleToDonate = true
            return 0
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yy"
        
        guard let lastDonationDate = dateFormatter.date(from: dataUltimaDoacao) else {
            isEligibleToDonate = true
            return 0
        }
        
        let currentDate = Calendar.current.startOfDay(for: Date())
        
        guard let nextEligibleDate = Calendar.current.date(byAdding: .month, value: 3, to: lastDonationDate) else {
            isEligibleToDonate = true
            return 0
        }
        
        let components = Calendar.current.dateComponents([.day], from: currentDate, to: nextEligibleDate)
        
        if let daysRemaining = components.day {
            isEligibleToDonate = daysRemaining <= 0
            return max(0, daysRemaining)
        }
        
        isEligibleToDonate = true
        return 0
    }
    
    private func updateDaysCount() {
        days = calculateDaysToNextDonation()
        
        if let ultimaData = ultimaDataDoacao {
            atualizarProximaDataDoacao(ultimaData: ultimaData)
        }
    }
    
    private func atualizarProximaDataDoacao(ultimaData: String) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yy"
        
        guard let dataUltimaDoacao = dateFormatter.date(from: ultimaData),
              let proximaDataDoacao = Calendar.current.date(byAdding: .month, value: 3, to: dataUltimaDoacao) else {
            return
        }
        
        let proximaDataString = dateFormatter.string(from: proximaDataDoacao)
        
        if let user = users.first {
            user.dataProximaDoacao = proximaDataString
            
            do {
                try user.managedObjectContext?.save()
            } catch {
                // Erro ao salvar
            }
        }
    }
    
    private var donationMessage: String {
        return isEligibleToDonate ? "VOCÊ JÁ PODE DOAR NOVAMENTE!" : "PARA PRÓXIMA DOAÇÃO"
    }
    
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                ZStack(alignment: .center) {
                    Image("calendario")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 100, height: 100)
                        .shadow(radius: 2)
                    
                    Text(isEligibleToDonate ? "0" : "\(days)")
                        .font(.system(size: 46))
                        .fontWeight(.bold)
                        .foregroundColor(Color.black)
                        .padding(.top, 20)
                }
                
                VStack(alignment: .leading) {
                    Text(isEligibleToDonate ? "AGORA" : "DIAS")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color.red)
                    
                    Text(donationMessage)
                        .fontWeight(.medium)
                        .foregroundColor(Color.red)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.trailing, 10)
            }
            .padding(.horizontal, 5)
            
            if isEligibleToDonate {
                Button(action: {
                    if let url = URL(string: "https://www.hemocentro.unicamp.br/doacao-de-sangue/") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("Agendar doação")
                        .font(.headline)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .foregroundColor(.white)
                        .background(Color.red)
                        .cornerRadius(8)
                }
                .padding(.top, 5)
                .buttonStyle(PlainButtonStyle())
            }
            
            if let ultimaData = ultimaDataDoacao {
                HStack {
                    Text("Última doação: ")
                        .font(.footnote)
                    Text(ultimaData)
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                }
                .padding(.top, 5)
            }
        }
        .onAppear {
            updateDaysCount()
            
            timer = Timer.publish(every: 86400, on: .main, in: .common)
            cancellable = timer.connect() as? AnyCancellable
        }
        .onDisappear {
            cancellable?.cancel()
        }
        .onReceive(timer) { _ in
            updateDaysCount()
        }
        .onChange(of: users.first?.dataDoacao) { _ in
            updateDaysCount()
        }
    }
}

#Preview {
    CalendarioView(cardView: CardViewModel())
}
