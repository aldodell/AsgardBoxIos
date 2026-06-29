//
//  Measurements.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 12/1/26.
//

import SwiftUI

//TODO: Contar las peticiones para denegar cuando se pasen de cantidad de alumnos por un turno

struct MeasurementsScreen: View {

    @State var measurements: [BodyMeasurement] = []
    @State var snackBarMessage: String = ""

    var body: some View {

        SnackBar2($snackBarMessage, duration: 1) {
            FloatButton {
                ScrollView {
                    LazyVStack(alignment: .leading) {
                        ForEach($measurements, id: \.timestamp) { measurement in
                            MeasurementCard(
                                measurement,
                                save: { m in
                                    Task {
                                        do {
                                            try await m.save()
                                            snackBarMessage = "Guardado"
                                        } catch {
                                            print(error)
                                            snackBarMessage =
                                                "Error saving \(error)"
                                        }
                                       
                                    }

                                },
                                delete: { m in
                                    Task {
                                        do {
                                            try await m.delete {
                                                snackBarMessage =
                                                    "Deleted"
                                                measurements.removeAll(where: {
                                                    $0.id == m.id
                                                })
                                            }
                                        } catch {
                                            print(error)
                                            snackBarMessage =
                                                "Error deleting \(error)"
                                        }
                                       

                                    }

                                }
                            )
                        }
                    }
                    Spacer(minLength: 100)
                    Text("Up")
                }
                .onAppear {
                    Task {
                        if let userId = User.userId {
                            do {
                                let c = try await BodyMeasurement.load(
                                    userId: userId
                                )
                                measurements.removeAll()
                                measurements.append(contentsOf: c)
                            } catch {
                                print("Error obteniendo las medidas: \(error)")
                            }
                        }
                    }
                }
            } action: {  // del FloatButton

                if let userId = User.userId {

                    let m = BodyMeasurement(
                        id: UUID().uuidString,
                        userId: userId,
                        weight: 0,
                        height: 0,
                        bodyFatIndex: 0,
                        bodyMassIndex: 0,
                        timestamp: Date.now.timeIntervalSince1970 * 1000
                    )

                    measurements.insert(m, at: 0)

                }
            }
        }
    }

}

#Preview {
    MeasurementsScreen()
}
