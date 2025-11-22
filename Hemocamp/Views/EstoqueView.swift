import SwiftUI

func logicaSangue(tipoSanguineo: String) -> [String] {
    var tiposReceptores : [String]
    
    if tipoSanguineo == "A+"{
        tiposReceptores = ["A+", "AB+"]
    } else if tipoSanguineo == "A-"{
        tiposReceptores = ["A+", "A-", "AB+", "AB-"]
    } else if tipoSanguineo == "B+"{
        tiposReceptores = ["B+", "AB+"]
    }else if tipoSanguineo == "B-"{
        tiposReceptores = ["B+", "B-", "AB+", "AB-"]
    } else if tipoSanguineo == "AB+"{
        tiposReceptores = ["AB+"]
    }else if tipoSanguineo == "AB-"{
        tiposReceptores = ["AB+", "AB-"]
    }else if tipoSanguineo == "O+"{
        tiposReceptores = ["A+","B+", "O+", "AB+"]
    }else if tipoSanguineo == "O-"{
        tiposReceptores = ["A+","B+", "O+", "AB+", "A-","B-", "O-", "AB-"]
    }
    else{
        tiposReceptores = []
    }
    return tiposReceptores
}

func searchElement(array: [String], element: String) -> Bool {
   for ele in array {
      if ele == element {
         return true
      }
   }
   return false
}


struct Estoque_View: View {
    @Binding var tipoUsuario:String
    
    @State private var estoqueAPos = "Médio"
    @State private var estoqueANeg = "Médio"
    @State private var estoqueBPos = "Alto"
    @State private var estoqueBNeg = "Médio"
    @State private var estoqueABPos = "Alto"
    @State private var estoqueABNeg = "Baixo"
    @State private var estoqueOPos = "Médio"
    @State private var estoqueONeg = "Médio"
    
    var body: some View {
        VStack{
            estoqueProgress(tipoSanguineo: "A+", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueAPos)
            estoqueProgress(tipoSanguineo: "A-", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueANeg)
            estoqueProgress(tipoSanguineo: "B+", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueBPos)
            estoqueProgress(tipoSanguineo: "B-", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueBNeg)
            estoqueProgress(tipoSanguineo: "AB+", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueABPos)
            estoqueProgress(tipoSanguineo: "AB-", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueABNeg)
            estoqueProgress(tipoSanguineo: "O+", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueOPos)
            estoqueProgress(tipoSanguineo: "O-", tipoUsuarioAux: tipoUsuario, estoqueTipo: estoqueONeg)
        }
    }
    
    
    struct estoqueProgress: View{
        let tipoSanguineo: String
        let estoqueTipo: String
        let tipoReceptores: [String]
        let tipoUsuarioAux: String
        
        init(tipoSanguineo: String, tipoUsuarioAux: String, estoqueTipo: String) {
            self.tipoSanguineo = tipoSanguineo
            self.estoqueTipo = estoqueTipo
            self.tipoUsuarioAux = tipoUsuarioAux
            tipoReceptores = logicaSangue(tipoSanguineo: tipoUsuarioAux)
        }
        
        var body: some View{
            HStack{
                
                if searchElement(array: tipoReceptores, element: tipoSanguineo){
                    Text(tipoSanguineo)
                        .foregroundColor(.white)
                        .frame(width: 40, height: 35)
                        .background(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }else {
                    Text(tipoSanguineo)
                        .foregroundColor(.black)
                        .frame(width: 40, height: 35)
                        .background(.tertiary)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                Spacer(minLength: 16)
                
                if estoqueTipo == "Baixo"{
                        ProgressView(
                            value: 100,
                            total: 100)
                        .tint(.red)
                        ProgressView(
                            value: 0,
                            total: 100)
                        .tint(.red)
                        ProgressView(
                            value: 0,
                            total: 100)
                        .tint(.red)
                }else if estoqueTipo == "Médio"{
                    ProgressView(
                        value: 100,
                        total: 100)
                    .tint(.red)
                    ProgressView(
                        value: 100,
                        total: 100)
                    .tint(.red)
                    ProgressView(
                        value: 0,
                        total: 100)
                    .tint(.red)
                } else if estoqueTipo == "Alto"{
                    ProgressView(
                        value: 100,
                        total: 100)
                    .tint(.red)
                    ProgressView(
                        value: 100,
                        total: 100)
                    .tint(.red)
                    ProgressView(
                        value: 100,
                        total: 100)
                    .tint(.red)
                }
            }
            if tipoSanguineo == "O-"{
            
            } else{
                Divider()
                    .padding(.leading, 46)
            }
        }
    }
    
}

#Preview {
    @State var tipoSanguineo: String = "A+"
    
    Estoque_View(tipoUsuario: $tipoSanguineo)
}
