//
//  Card.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 27/4/26.
//

import SwiftUI

struct Card<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()

    }

    var body: some View {
        VStack {
            content
        }
        
        .padding()
        .cornerRadius(10)
        .border(SeparatorShapeStyle(), width: 1)
        .shadow(radius: 5)
    }

}

#Preview {
    Card {
        Text("Hola mundo")
    }
}

/*
 struct ContenedorPersonalizado<Content: View>: View {
     let titulo: String
     let contenido: Content

     // El @ViewBuilder permite pasar múltiples vistas como un bloque
     init(titulo: String, @ViewBuilder contenido: () -> Content) {
         self.titulo = titulo
         self.contenido = contenido()
     }

     var body: some View {
         VStack(alignment: .leading, spacing: 10) {
             Text(titulo)
                 .font(.headline)

             // Aquí se renderizan los componentes internos
             contenido
                 .padding()
                 .background(Color.gray.opacity(0.1))
                 .cornerRadius(10)
         }
         .padding()
     }
 }
 */

/*
 VStack(alignment: .leading) {
     Text("Title").font(.headline)
     Text("Description text goes here.")
 }
 .padding() // Inner content spacing
 .background(Color(.systemBackground)) // Background color
 .cornerRadius(12) // Rounded corners
 .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2) // Elevation
 .padding() // Outer spacing from other views
 */
