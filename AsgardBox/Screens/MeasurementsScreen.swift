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
    @State var showInfoDialog = false

    @State var showRegistrationDialog = false
    @State var goToAccountCenter = false

    var body: some View {
        if measurements.count == 0 {
            Text("Tap add button to create a new measure.")
        }

        Button(
            "Information about data",
            systemImage: "info.circle"

        ) {
            showInfoDialog = true
        }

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
                                            snackBarMessage = "Saved"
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
                    Spacer(minLength: 200)

                }

                .navigationDestination(isPresented: $goToAccountCenter) {
                    AccountCenterScreen2()
                }

                .alert(
                    "Registration required: To take advantage of this application's potential, you need to register. It is very simple and takes very little time. We invite you to please consider registering now. Registration is free.",
                    isPresented: $showRegistrationDialog
                ) {
                    Button("Go to accounts center") {
                        goToAccountCenter = true
                    }
                }

                .sheet(isPresented: $showInfoDialog) {
                    MesurementExplicationSheet()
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

                guard User.userId != nil else {
                    showRegistrationDialog = true
                    return

                }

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
