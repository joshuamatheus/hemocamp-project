import SwiftUI
import CoreData
import Combine

func porcentagem(feedback: Double) -> Double {
    return feedback / 13.0
}

func percentualInverso(valor: Double) -> Double {
    return 1.0 - valor
}

func formatarPorcentagemInteira(valor: Double) -> String {
    let percentVal = round(valor * 100)
    return String(format: "%d%%", Int(percentVal))
}

struct GaugeProgressStyle: ProgressViewStyle {
    var strokeColor = Color.red
    var strokeWidth = 25.0
    
    func makeBody(configuration: Configuration) -> some View {
        let fractionCompleted = configuration.fractionCompleted ?? 0

        return ZStack {
            Circle()
                .trim(from: 0, to: fractionCompleted)
                .stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct GraphView: View {
    
    @State private var progress = 0.0
    @State private var texto = "0%"
    @State private var showingCase = false
    @State private var showingSheet = false
    @State var currentPage = 0
    @State private var showingQuiz = false
    @State var toggleOK = true
    @EnvironmentObject var userData: UserData
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var animationAmount = 0.0
    
    @State private var initialSaudeData: Double = 0
    @State private var initialEstiloData: Double = 0
    @State private var initialMaternidadeData: Double = 0
    @State private var initialDefinitivoData: Double = 0
    
    @State private var progressUpdateTask: DispatchWorkItem?
    
    var body: some View {
        
        let points = userData.saudeData + userData.estiloData + userData.maternidadeData
        let definitivo = userData.definitivoData
        
        VStack (spacing: 32) {
            Spacer()
            
            ZStack {
                ProgressView(value: animationAmount, total: 1.0)
                    .progressViewStyle(GaugeProgressStyle())
                    .frame(width: 200, height: 200, alignment: .center)
                    .contentShape(Rectangle())
                
                Text("\(texto)")
                    .font(.system(size: 36))
                    .animation(.none)
            }
            .onAppear {
                atualizarProgressoDebounce(points: points, definitivo: definitivo)
            }
            
            HStack {
                Spacer()
                
                Button {
                    initialSaudeData = userData.saudeData
                    initialEstiloData = userData.estiloData
                    initialMaternidadeData = userData.maternidadeData
                    initialDefinitivoData = userData.definitivoData
                    
                    showingSheet = true
                } label: {
                    Text("Estou elegível?")
                        .foregroundColor(Color("4"))
                }
                .sheet(isPresented: $showingSheet, onDismiss: {
                    if !showingQuiz {
                        userData.saudeData = initialSaudeData
                        userData.estiloData = initialEstiloData
                        userData.maternidadeData = initialMaternidadeData
                        userData.definitivoData = initialDefinitivoData
                    }
                }) {
                    responderSheet
                }
            }
            .padding(.vertical)
        }
    }
    
    private func updateGraphIfNeeded() {
        let currentPoints = userData.saudeData + userData.estiloData + userData.maternidadeData
        let currentDefinitivo = userData.definitivoData
        atualizarProgressoDebounce(points: currentPoints, definitivo: currentDefinitivo)
    }
    
    private func resetarDados() {
        userData.saudeData = 0
        userData.estiloData = 0
        userData.maternidadeData = 0
        userData.definitivoData = 0
        currentPage = 0
        toggleOK = true
    }
    
    private func atualizarProgressoDebounce(points: Double, definitivo: Double) {
        progressUpdateTask?.cancel()
        
        let task = DispatchWorkItem {
            atualizarProgresso(points: points, definitivo: definitivo)
        }
        
        progressUpdateTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: task)
    }
    
    private func atualizarProgresso(points: Double, definitivo: Double) {
        if definitivo != 0 {
            withAnimation(.easeInOut(duration: 1.0)) {
                self.animationAmount = 0.0
            }
            self.texto = "0%"
            self.progress = 0.0
        } else {
            if points == 0 {
                withAnimation(.easeInOut(duration: 1.0)) {
                    self.animationAmount = 0.0
                }
                self.texto = "0%"
                self.progress = 0.0
            } else {
                let percentualDireto = porcentagem(feedback: points)
                let percentualFinal = percentualInverso(valor: percentualDireto)
                
                withAnimation(.easeInOut(duration: 1.0)) {
                    self.animationAmount = percentualFinal
                }
                
                self.texto = formatarPorcentagemInteira(valor: percentualFinal)
                self.progress = percentualFinal
            }
        }
    }
    
    var responderSheet: some View {
        VStack {
            Text("Elegibilidade")
                .padding(.top, 10)
                .foregroundColor(.primary)
                .fontWeight(.bold)

            Spacer()

            Button {
                resetarDados()
                showingQuiz = true
            } label: {
                Text("Responder questionário")
                    .frame(height: UIScreen.main.bounds.height/20)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding()
          
            Button {
                userData.saudeData = initialSaudeData
                userData.estiloData = initialEstiloData
                userData.maternidadeData = initialMaternidadeData
                userData.definitivoData = initialDefinitivoData
                
                showingSheet = false
            } label: {
                Text("Não quero verificar agora")
            }

            Spacer()

        }
        .sheet(isPresented: $showingQuiz, onDismiss: {
            if showingSheet {
                currentPage = 0
                toggleOK = true
            }
        }) {
            responerQuestionario
        }
        .presentationDetents([.height(UIScreen.main.bounds.height / 4)])
    }
    
    var responerQuestionario: some View {
        VStack (spacing: 32) {
            TabView (selection: $currentPage) {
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
                currentPage = 0
                toggleOK = true
            }
            
            .onChange(of: currentPage) { value in
                if value == 3 {
                    toggleOK = false
                } else {
                   // toggleOK = true
                }
            }
            
            Button {
                showingSheet = false
                showingQuiz = false
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    let currentPoints = userData.saudeData + userData.estiloData + userData.maternidadeData
                    let currentDefinitivo = userData.definitivoData
                    
                    atualizarProgressoDebounce(points: currentPoints, definitivo: currentDefinitivo)
                }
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
}
