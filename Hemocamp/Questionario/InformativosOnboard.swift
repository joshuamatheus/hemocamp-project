import SwiftUI

struct Informativos: View {
    
    var body: some View {

            VStack (spacing: 16) {
                
                Text("""
                    O questionário não anula o exame prévio a doação feito pelo(a) profissional, apenas apresenta uma ideia do quão elegível você está para a doação no momento da resposta do questionário.\n
                    Marque **todas as opções** que caracterizam um impeditivo para a sua doação. \n
                    Para mais informações sobre pré-requisitos e ações a se tomar no dia da doação, confira Informações Pré doação. \n
                    
                    """)
                    .font(.system(size: 17))

                Text("Entre no site da [Pró Sangue](https://www.prosangue.sp.gov.br/artigos/requisitos_basicos_para_doacao.html) para todas as informações completas.")
                    .font(.system(size: 17))
                    .frame(maxWidth: .infinity)
                
            }
    }
}






