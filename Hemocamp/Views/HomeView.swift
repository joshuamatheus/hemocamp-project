//
//  HomeView.swift
//  Hemocamp
//
//  Created by Joshua on 21/08/23.
//

import SwiftUI
import UIKit

struct HomeView: View {
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @EnvironmentObject var userData: UserData
    @ObservedObject var cardView: CardViewModel
    @AppStorage("tipoSanguineo") private var tipoSanguineo: String = "--"
    @State private var showingSheet = false
    @State private var showingQuiz = false
    @State private var toggleOK = true
    @State private var dynamicTitle: String = "Visitante"
    @State private var currentPage = 0
    
    @FetchRequest(fetchRequest: User.all()) private var users: FetchedResults<User>
    
    enum TipoSanguineo: String, CaseIterable {
        case aPositivo = "A+"
        case aNegativo = "A-"
        case bPositivo = "B+"
        case bNegativo = "B-"
        case abPositivo = "AB+"
        case abNegativo = "AB-"
        case oPositivo = "O+"
        case oNegativo = "O-"
    }
    
    private func lowercaseExceptFirstLetter(_ input: String) -> String {
        guard let firstChar = input.first else { return "" }
        let remainingChars = String(input.dropFirst()).lowercased()
        return String(firstChar) + remainingChars
    }
    
    var body: some View {
        NavigationView {
            List {
                estoqueSection
                
                calendarioSection
                
                elegibilidadeSection
            }
            .onAppear {
                setupAppearance()
                configurarNomeUsuario()
                configurarNotificacoes()
            }
            .navigationTitle("Olá, \(dynamicTitle)!")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    menuTipoSanguineo
                }
            }
        }
    }
    
    private var estoqueSection: some View {
        Section(header: Text("Estoque de Sangue"),
                footer: Text("Estoque no banco de sangue do hemocentro do Hospital das Clínicas da Unicamp. Os tipos sanguíneos destacados são relativos aos que poderiam ser receptores de uma doação de seu tipo sanguíneo.")) {
            Estoque_View(tipoUsuario: $tipoSanguineo)
        }
    }
    
    private var calendarioSection: some View {
        Section(header: Text("CALENDÁRIO"),
                footer: Text("Tempo para sua próxima doação. Caso não esteja de acordo, atualize sua carteirinha.")) {
            CalendarioView(cardView: cardView)
        }
    }
    
    private var elegibilidadeSection: some View {
        Section(header: Text("ELEGIBILIDADE"),
                footer: Text("Responda o questionário para saber o quão pronto você está para doar sangue. A porcentagem é relativa ao momento que responde o questionário.")) {
            Button {
                showingSheet = true
            } label: {
                HStack {
                    Image(systemName: "questionmark.bubble.fill")
                        .foregroundColor(Color("3"))
                    Text("Responder questionário")
                        .foregroundColor(Color.primary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(Color.secondary)
                }
            }
            .sheet(isPresented: $showingSheet) {
                informativoSheetView
            }
            .sheet(isPresented: $showingQuiz) {
                quizSheetView
            }
        }
    }
    
    private var informativoSheetView: some View {
        VStack(spacing: 32) {
            Informativos()
            Button {
                showingSheet = false
                showingQuiz = true
            } label: {
                Text("Responder questionário")
                    .frame(height: UIScreen.main.bounds.height/20)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
        .padding()
    }
    
    private var quizSheetView: some View {
        VStack(spacing: 32) {
            TabView(selection: $currentPage) {
                Estilo().tag(0)
                Saude().tag(1)
                Maternidade().tag(2)
                Definitivo().tag(3)
            }
            .tabViewStyle(PageTabViewStyle())
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .frame(width: UIScreen.main.bounds.width - 32, height: UIScreen.main.bounds.height/1.5)
            .cornerRadius(20)
            .onAppear {
                resetarDados()
            }
            .onChange(of: currentPage) { value in
                toggleOK = value != 3
            }
            
            Button {
                showingQuiz.toggle()
            } label: {
                Text("Finalizar questionário")
                    .frame(height: UIScreen.main.bounds.height/20)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding()
            .disabled(toggleOK)
        }
    }
    
    private var menuTipoSanguineo: some View {
        Menu {
            ForEach(TipoSanguineo.allCases, id: \.self) { tipo in
                Button(tipo.rawValue) {
                    tipoSanguineo = tipo.rawValue
                }
            }
        } label: {
            Text(tipoSanguineo)
                .foregroundColor(.white)
                .frame(width: 35, height: 35)
                .background(Color("3"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
    
    func setupAppearance() {
        UIPageControl.appearance().currentPageIndicatorTintColor = UIColor(named: "3")
        UIPageControl.appearance().pageIndicatorTintColor = UIColor.black.withAlphaComponent(0.2)
    }
    
    func configurarNomeUsuario() {
        if let lastUser = users.last {
            if let firstName = lastUser.nome?.components(separatedBy: " ").first {
                let firstLetter = firstName.prefix(1).capitalized
                let restOfName = firstName.dropFirst().lowercased()
                let name = String(firstLetter) + String(restOfName)
                dynamicTitle = name
            }
        }
    }
    
    func configurarNotificacoes() {
        let defaults = UserDefaults.standard
        let notificationConfigured = defaults.bool(forKey: "notificationConfigured")
        
        if !notificationConfigured {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
                if success {
                    self.agendarNotificacaoDiaria()
                    defaults.set(true, forKey: "notificationConfigured")
                } else if let error = error {
                    print("Erro ao configurar notificações: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func agendarNotificacaoDiaria() {
        let content = UNMutableNotificationContent()
        content.title = "Doe sangue"
        content.subtitle = "Nós precisamos de você!"
        content.sound = UNNotificationSound.default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 10
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "doacaoSangue", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Erro ao agendar notificação: \(error)")
            } else {
                print("Notificação agendada com sucesso")
            }
        }
    }
    
    func resetarDados() {
        userData.saudeData = 0
        userData.estiloData = 0
        userData.maternidadeData = 0
        userData.definitivoData = 0
        currentPage = 0
        toggleOK = true
    }
}

#Preview{
    HomeView(cardView: CardViewModel())
}
