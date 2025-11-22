//
//  NoCardView.swift
//  Hemocamp
//
//  Created by Joshua on 29/08/23.
//

import SwiftUI
import VisionKit

struct NoCardView: View {
    
    @ObservedObject var viewModel: CardViewModel
    @State private var showScanner = false
    
    var body: some View {
        NavigationView{
            
            VStack {
                Text("Sem cartão de doação")
                    .font(.title.bold())
                Text("Escaneie seu cartão")
                    .font(.callout)
            }
            
            .navigationTitle("Cartão do doador")
            .navigationBarItems(trailing: Button(action: {
                showScanner = true
            }, label: {
                Label("", systemImage: "plus")
            }))
            // Este é o modificador que apresenta o scanner quando showScanner = true
            .sheet(isPresented: $showScanner) {
                DocumentScannerView(viewModel: viewModel)
            }
        }
        .alert(isPresented: $viewModel.alertShown) {
            Alert(
                title: Text("Informação"),
                message: Text(viewModel.errorMessage ?? "Operação concluída com sucesso"),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}

struct DocumentScannerView: UIViewControllerRepresentable {
    var viewModel: CardViewModel
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        return viewModel.getDocumentCameraViewController()
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {
    }
}

#Preview {
    NoCardView(viewModel: CardViewModel())
}
