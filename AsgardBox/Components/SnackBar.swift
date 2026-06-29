//
//  SnackBar.swift
//  Gaudentibus horae
//
//  Created by Aldo Dell Uomini on 26/3/26.
//

import SwiftUI


import SwiftUI

struct SnackBar: View {
    @Binding var message: String // Escucha cambios en el mensaje
    @State private var isShowing: Bool = false
    var duration: Double = 3.0

    var body: some View {
        VStack {
            Spacer()
            if isShowing {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(Capsule().fill(Color.black.opacity(0.85)))
                    .shadow(radius: 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.bottom, 50)
        .animation(.spring(), value: isShowing)
        // AQUÍ ESTÁ LA MAGIA: Reacciona a cada cambio del mensaje
        .onChange(of: message) { _, newValue in
            if !newValue.isEmpty {
                showSnackBar()
            }
        }
    }

    private func showSnackBar() {
        isShowing = true
        
        // Timer para resetear el estado
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            withAnimation {
                isShowing = false
                message = "" // Limpiamos para que pueda dispararse de nuevo con el mismo texto
            }
        }
    }
}

// EJEMPLO DE USO
struct MyView: View {
    @State private var toastMessage: String = ""

    var body: some View {
        ZStack {
            // Contenido de tu App
            VStack(spacing: 20) {
                Button("Send alert 🚨") {
                    toastMessage = "Error de conexión"
                }
                Button("Save 💾") {
                    toastMessage = "Guardado correctamente"
                }
            }

            // El componente SnackBar "flotando"
            SnackBar(message: $toastMessage)
        }
    }
}




#Preview {
    @Previewable @State var m = "Hola mundo i"
    SnackBar(message: $m)
        .onAppear{
            DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: {
                m = "mundo"
            })
        }
}
