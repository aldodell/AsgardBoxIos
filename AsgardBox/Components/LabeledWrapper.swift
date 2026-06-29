//
//  LabeledWrapper.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 29/4/26.
//

import SwiftUI

struct LabeledWrapper<Content: View>: View {
    let label: LocalizedStringKey
    let content: Content

    // El foco ahora es interno
    @FocusState private var isInternalFocused: Bool

    init(
        _ label: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) {
        self.label = label
        self.content = content()
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 1) {
            Text(label)
            
            content
                .frame(maxWidth: .infinity)
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(lineWidth: 1)

                }

        }
      
        
    }
}

#Preview {

    @Previewable @State var val = ""

    VStack(alignment: .leading) {
        LabeledWrapper("Etiqueta de prueba") {
            TextField("Epale", text: $val)
        }
        .padding()

        LabeledWrapper("Etiqueta") {
            Text("Hola")
        }

    }

}

/*
 content
     .focused($isInternalFocused) // Detecta el foco del elemento hijo
     .padding()
     .overlay(
         RoundedRectangle(cornerRadius: 8)
             .stroke(isInternalFocused ? Color.blue : Color.gray.opacity(0.5),
                     lineWidth: isInternalFocused ? 2 : 1)

     )
     .overlay(
         Text(label)
             .font(.caption)
             .fontWeight(isInternalFocused ? .bold : .regular)
             .padding(.horizontal, 5)
             .background(Color(UIColor.systemBackground))
             .foregroundColor(isInternalFocused ? Color.blue : .gray)
             .offset(x: 12, y: -10),
         alignment: .topLeading
     )
     .padding(.top, 10)
     .animation(.easeInOut(duration: 0.2), value: isInternalFocused)
     // Permite que al tocar el borde también se active el foco del hijo
     .onTapGesture {
         isInternalFocused = true
     }
 */

