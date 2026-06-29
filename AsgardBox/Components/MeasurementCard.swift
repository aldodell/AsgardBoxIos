//
//  MeasurementCard.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 29/4/26.
//

import SwiftUI

struct MeasurementCard: View {

    @Binding var measurement: BodyMeasurement
    var save: (BodyMeasurement) -> Void
    var delete: (BodyMeasurement) -> Void
    private var fecha: String
    private var numberFormatter: NumberFormatter
    @FocusState private var onFocus: Bool

    init(
        _ measurement: Binding<BodyMeasurement>,
        save: @escaping (BodyMeasurement) -> Void,
        delete: @escaping (BodyMeasurement) -> Void

    ) {
        self._measurement = measurement
        self.save = save
        self.delete = delete

        fecha = Date(
            timeIntervalSince1970: measurement.timestamp.wrappedValue / 1000
        )
        .formatted(date: .numeric, time: .omitted)

        numberFormatter = {
            let f = NumberFormatter()
            f.numberStyle = .decimal
            // AQUÍ ESTÁ LA MAGIA: Si es 0, muestra cadena vacía
            f.zeroSymbol = ""
            return f
        }()
    }

    var body: some View {
        Card {

            Text(
                fecha
            )

            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )

            Rectangle()
                .frame(height: 2)  // Altura de la línea
                .foregroundColor(.accentColor)  // Color de la línea

            HStack {
                LabeledWrapper("Weight \(units.weight)") {
                    TextField(
                        "Weight",
                        value:
                            $measurement.weight,
                        formatter: numberFormatter
                    )
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .padding(8)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
                    .focused($onFocus)
                }

                LabeledWrapper("Height \(units.height)") {
                    TextField(
                        "Height",
                        value:
                            $measurement.height,
                        formatter: numberFormatter
                    )
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .padding(8)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
                    .focused($onFocus)
                }
            }

            HStack {
                LabeledWrapper("Body mass index") {
                    TextField(
                        "Body mass index",
                        value:
                            $measurement.bodyMassIndex,
                        formatter: numberFormatter
                    )
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .padding(8)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
                    .focused($onFocus)
                }

                LabeledWrapper("Body fat index") {
                    TextField(
                        "Body fat index",
                        value:
                            $measurement.bodyFatIndex,
                        formatter: numberFormatter
                    )
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .padding(8)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
                    .focused($onFocus)
                }
            }

            HStack {
                Button {
                    measurement.calculate()
                    onFocus = false

                } label: {
                    Text("Calculate")

                }

                Spacer()

                Button(role: .destructive) {
                    onFocus = false
                    delete(measurement)

                } label: {
                    Text("Delete")

                }

                Spacer()

                Button {
                    onFocus = false
                    save(measurement)

                } label: {
                    Text("Save")

                }
            }

        }
        .padding()

    }
}

#Preview {
    @Previewable @State var m = BodyMeasurement(
        id: "",
        userId: "String",
        weight: 100,
        height: 180,
        bodyFatIndex: 1,
        bodyMassIndex: 2,
        timestamp: 0
    )
    MeasurementCard(
        $m,
        save: { _ in },
        delete: { _ in }
    )
}
