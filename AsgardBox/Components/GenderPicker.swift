import SwiftUI

struct GenderPickerBox: View {
    @Binding var gender: String

    var body: some View {

        GeometryReader { geometry in

            HStack(alignment: .top) {

                ZStack {
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width / 2)  // Mitad exacta del ancho

                    Image(systemName: "figure.stand")
                        .resizable()  // Permite cambiar el tamaño
                        .scaledToFit()  // Mantiene la proporción del ícono
                        .frame(
                            width: geometry.size.width / 3,
                            height: geometry.size.height / 3
                        )  // Tamaño del ícono
                        .foregroundColor(.white)  // Color del ícono

                    if gender == "Male" {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(
                                width: geometry.size.width / 2,
                                height: geometry.size.height / 2
                            )
                    }
                }
                .onTapGesture {
                    self.gender = "Male"
                }

                ZStack {
                    Rectangle()
                        .fill(Color.pink)
                        .frame(width: geometry.size.width / 2)  // Mitad exacta del ancho

                    Image(systemName: "figure.stand.dress")
                        .resizable()  // Permite cambiar el tamaño
                        .scaledToFit()  // Mantiene la proporción del ícono
                        .frame(
                            width: geometry.size.width / 3,
                            height: geometry.size.height / 3
                        )  // Tamaño del ícono
                        .foregroundColor(.white)  // Color del ícono

                    if gender == "Female" {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(
                                width: geometry.size.width / 2,
                                height: geometry.size.height / 2
                            )
                    }
                }
                .onTapGesture {
                    self.gender = "Female"
                }

            }

        }

    }
}

struct GenderPickerBox2: View {
    @Binding var gender: String

    var body: some View {

        GeometryReader { geometry in

            HStack(spacing: 0) {  // spacing: 0 elimina espacios intermedios

                ZStack {
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width / 2)  // Mitad exacta del ancho

                    Image(systemName: "figure.stand")
                        .resizable()  // Permite cambiar el tamaño
                        .scaledToFit()  // Mantiene la proporción del ícono
                        .frame(
                            width: geometry.size.width / 3,
                            height: geometry.size.height / 3
                        )  // Tamaño del ícono
                        .foregroundColor(.white)  // Color del ícono

                    if gender == "Male" {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(
                                width: geometry.size.width / 2,
                                height: geometry.size.height / 2
                            )
                    }

                }
                .onTapGesture {
                    self.gender = "Male"
                }
                .frame(width: geometry.size.width / 2)

                ZStack {
                    Rectangle()
                        .fill(Color.pink)
                        .frame(width: geometry.size.width / 2)  // Mitad exacta del ancho

                    Image(systemName: "figure.stand.dress")
                        .resizable()  // Permite cambiar el tamaño
                        .scaledToFit()  // Mantiene la proporción del ícono
                        .frame(
                            width: geometry.size.width / 3,
                            height: geometry.size.height / 3
                        )  // Tamaño del ícono
                        .foregroundColor(.white)  // Color del ícono

                    if gender == "Female" {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(
                                width: geometry.size.width / 2,
                                height: geometry.size.height / 2
                            )
                    }

                }
                .onTapGesture {
                    self.gender = "Female"
                }
                .frame(width: geometry.size.width / 2)

            }
        }

    }

}

struct GenderPicker: View {
    @Binding var gender: String

    // Dimensiones fijas del componente
    private let trackWidth: CGFloat = 200
    private let trackHeight: CGFloat = 60
    private let knobSize: CGFloat = 52

    // Calcula la posición del selector según el string de género
    private var isMale: Bool { gender == "Male" }

    var body: some View {
        ZStack {
            // Fondo del control (Track)
            Capsule()
                .fill(Color(.systemGroupedBackground))
                .frame(width: trackWidth, height: trackHeight)
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)

            // Iconos fijos de fondo (Gris claro cuando no están seleccionados)
            HStack {
                Image(systemName: "figure.stand")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(isMale ? .clear : .gray.opacity(0.5))
                    .frame(width: knobSize)

                Spacer()

                Image(systemName: "figure.stand.dress")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(!isMale ? .clear : .gray.opacity(0.5))
                    .frame(width: knobSize)
            }
            .frame(width: trackWidth - 16)

            // Selector Deslizable (Knob) con el icono activo
            GeometryReader { geometry in
                let padding: CGFloat = 4
                let maxOffset = trackWidth - knobSize - (padding * 2)

                // Determina la posición final basada en el estado
                let xOffset = isMale ? 0 : maxOffset

                Circle()
                    .fill(isMale ? Color.blue : Color.pink)
                    .frame(width: knobSize, height: knobSize)
                    .overlay(
                        Image(
                            systemName: isMale
                                ? "figure.stand" : "figure.stand.dress"
                        )
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    )
                    .shadow(
                        color: (isMale ? Color.blue : Color.pink).opacity(0.4),
                        radius: 6,
                        x: 0,
                        y: 3
                    )
                    .offset(x: xOffset)
                    .padding(.horizontal, padding)
                    .frame(maxHeight: .infinity)
                    // Gesto de arrastre (Swipe)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                // Cambia el estado a mitad del camino del deslizamiento
                                if value.translation.width > maxOffset / 2 {
                                    gender = "Female"
                                } else if value.translation.width < -maxOffset
                                    / 2
                                {
                                    gender = "Male"
                                }
                            }
                    )
            }
            .frame(width: trackWidth, height: trackHeight)
        }
        // Permite cambiar de género también haciendo un toque simple (Tap)
        .onTapGesture {
            gender = isMale ? "Female" : "Male"
        }
        // Animación fluida al cambiar entre estados
        .animation(
            .spring(response: 0.35, dampingFraction: 0.75),
            value: gender
        )
    }
}

#Preview {
    @Previewable @State var gender = "Male"
    GenderPickerBox(gender: $gender)
        .padding()
        .frame(height: 100)
}

#Preview {
    @Previewable @State var gender = "Male"
    GenderPicker(gender: $gender)
}
