//
//  SnackBar2.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import SwiftUI

struct SnackBar2<Content: View>: View {

    var message: Binding<String>
    let content: Content
    let duration : Double

    init(
        _ messageText: Binding<String>,
        duration: Double = 3,
        @ViewBuilder  content: () -> Content,
        
    ) {
        self.message = messageText
        self.content = content()
        self.duration = duration
    }

    var body: some View {
        ZStack {
            content
            VStack {
                if !self.message.wrappedValue.isEmpty {
                    Text(LocalizedStringKey(message.wrappedValue))
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.white)  // Texto claro para contraste
                        .padding(12)  // Espacio entre el texto y el borde
                        .background(Color.black.opacity(0.8))  // Fondo oscuro
                        .cornerRadius(10)  // Bordes redondeados
                        .shadow(radius: 8)
                        .transition(.opacity)
                        .onAppear {
                            // Ejecuta el cierre después de 3 segundos
                            DispatchQueue.main.asyncAfter(deadline: .now() + duration)
                            {
                                withAnimation {  // Añade una animación al cambio
                                    self.message.wrappedValue = ""
                                }
                            }
                        }
                }
            }.padding()

        }
    }
}

#Preview {
    // SnackBar2()
}
/*
 truct FloatButton<Content: View>: View {

     let action: () -> Void
     let content: Content

     init(

         @ViewBuilder _ content: () -> Content,
         action: @escaping () -> Void,
     ) {
         self.action = action
         self.content = content()
     }

     var body: some View {

         ZStack {
             content

             VStack {
                 Spacer()
                 HStack {
                     Spacer()

                     Button(action: {
                        action()
                     }) {

 */
