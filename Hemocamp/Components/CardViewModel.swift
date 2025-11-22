import SwiftUI
import VisionKit
import Vision
import CoreData

final class CardViewModel: NSObject, ObservableObject, VNDocumentCameraViewControllerDelegate {
    
    @Published var documentScannerPresented = false
    @Published var errorMessage: String?
    @Published var image: UIImage?
    @Published var user: User
    @Published var alertShown: Bool = false
    @Published var doacoes: [String] = []
    
    @Published var userNome: String = ""
    @Published var userDoador: String = ""
    @Published var userDataDoacao: String = ""
    @Published var userProximaDoacao: String = ""
    
    private var context: NSManagedObjectContext
    
    override init() {
        self.context = UserProvider.shared.viewContext
        
        if let existingUser = UserProvider.shared.fetchCurrentUser() {
            self.user = existingUser
        } else {
            self.user = User(context: context)
        }
        
        super.init()
        
        if let existingUser = UserProvider.shared.fetchCurrentUser() {
            self.carregarDadosDoUsuario(existingUser)
        }
    }
    
    private func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
                print("Contexto salvo com sucesso")
            } catch {
                print("Erro ao salvar contexto: \(error)")
                context.rollback()
            }
        }
    }
    
    func handleError(_ error: Error?, message: String) {
        if let error = error {
            errorMessage = "\(message): \(error.localizedDescription)"
        } else {
            errorMessage = message
        }
        
        alertShown = true
    }
    
    func extractDataFromCardText(_ text: String) -> Bool {
        var foundFields: [String: String] = [:]
        
        let patterns = [
            "nome": "Nome:\\s*(.*?)(?:Documento|CPF|RG|$)",
            "doador": "Doador:\\s*(.*?)(?:Tipo|$)",
            "dataDoacao": "Doacao:\\s*(.*?)(?:Doe|$)",
            "proximaDoacao": "Doe\\s*a\\s*partir\\s*de\\s*(.*?)(?:Total|$)"
        ]
        
        for (field, pattern) in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                if let match = regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)) {
                    if let range = Range(match.range(at: 1), in: text) {
                        foundFields[field] = String(text[range]).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                }
            }
        }
        
        let oldDoacaoDate = user.dataDoacao
        
        if let nome = foundFields["nome"] { user.nome = nome }
        if let doador = foundFields["doador"] { user.doador = doador }
        if let dataDoacao = foundFields["dataDoacao"] {
            if let oldDate = oldDoacaoDate, !oldDate.isEmpty, oldDate != dataDoacao {
                self.salvarNoHistorico(oldDate)
            }
            
            user.dataDoacao = dataDoacao
        }
        if let proximaDoacao = foundFields["proximaDoacao"] { user.dataProximaDoacao = proximaDoacao }
        
        self.carregarDadosDoUsuario(user)
        
        let requiredFields = ["nome", "doador"]
        let allFieldsFound = requiredFields.allSatisfy { foundFields[$0] != nil }
        
        return allFieldsFound
    }
    
    private func salvarNoHistorico(_ dataDoacao: String) {
        if user.entity.attributesByName["historicoDoacoes"] != nil {
            var historico = user.historicoDoacoes as? [String] ?? []
            
            if !historico.contains(dataDoacao) {
                historico.append(dataDoacao)
                user.historicoDoacoes = historico as NSObject
            }
        } else {
            print("estou aqui")
            // armazenar apenas a data atual
        }
    }
    
    func recarregarDadosDoUsuario() {
        if let existingUser = UserProvider.shared.fetchCurrentUser() {
            DispatchQueue.main.async {
                self.user = existingUser
                self.carregarDadosDoUsuario(existingUser)
                self.objectWillChange.send()
            }
        }
    }
    
    func recognizeTextInImage(image: UIImage, completion: @escaping (String?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation], error == nil else {
                completion(nil)
                return
            }
            
            let text = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }.joined(separator: " ")
            
            completion(text)
        }
        
        request.recognitionLevel = .accurate
        
        do {
            try requestHandler.perform([request])
        } catch {
            print("Error: \(error)")
            completion(nil)
        }
    }
    
    func getDocumentCameraViewController() -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = self
        return controller
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        let lastImage = scan.imageOfPage(at: 0)
        
        DispatchQueue.main.async {
            self.image = lastImage
        }
        
        controller.dismiss(animated: true)
        
        let capturedImage = lastImage
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            self.recognizeTextInImage(image: capturedImage) { recognizedText in
                guard let text = recognizedText else {
                    DispatchQueue.main.async {
                        self.handleError(nil, message: "Não foi possível reconhecer o texto da carteirinha")
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    let success = self.extractDataFromCardText(text)
                    
                    if success {
                        self.saveContext()
                        
                        self.alertShown = true
                        self.errorMessage = nil
                    } else {
                        self.handleError(nil, message: "Não foi possível encontrar as informações necessárias na carteirinha. Por favor, tente novamente.")
                    }
                }
            }
        }
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
        controller.dismiss(animated: true)
        handleError(error, message: "Erro ao escanear o documento")
    }
    
    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        controller.dismiss(animated: true)
    }
    
    func carregarDadosDoUsuario(_ usuario: User) {
        self.userNome = usuario.nome ?? ""
        self.userDoador = usuario.doador ?? ""
        self.userDataDoacao = usuario.dataDoacao ?? ""
        self.userProximaDoacao = usuario.dataProximaDoacao ?? ""
        
        var todasDoacoes: [String] = []
        
        if let dataDoacao = usuario.dataDoacao, !dataDoacao.isEmpty {
            todasDoacoes.append(dataDoacao)
        }
        
        if usuario.entity.attributesByName["historicoDoacoes"] != nil {
            if let historico = usuario.historicoDoacoes as? [String], !historico.isEmpty {
                todasDoacoes.append(contentsOf: historico)
            }
        }
        
        self.doacoes = todasDoacoes.sorted { (data1, data2) -> Bool in
            return data1 > data2
        }
    }
}
