//
//  ScheduleScreen.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import FirebaseFirestore
import SwiftUI

struct ScheduleScreen: View {

    @State var snackBarMessage: String = ""
    @State var appointments: [Appointment] = []
    @State var courses: [Course] = []
    @State var timeBlocks: [TimeBlock] = []

    @State var showRegistrationDialog = false
    @State var goToAccountCenter = false

    var body: some View {

        if appointments.count == 0 {
            Text("Tap add button to create a new date.")
        }

        SnackBar2($snackBarMessage) {
            FloatButton {
                ScrollView {
                    LazyVStack {
                        ForEach(appointments, id: \.id) { appointment in
                            ScheduleCard(
                                courses: courses,
                                timeBlocks: timeBlocks,
                                appointment: appointment,
                                save: { app in
                                    Task {
                                        do {
                                            try await MyContent
                                                .save(
                                                    path: Paths.Firestore
                                                        .appointments,
                                                    data: app
                                                )
                                            snackBarMessage = "Saved"
                                        } catch {
                                            snackBarMessage =
                                                error.localizedDescription
                                        }
                                    }

                                },
                                delete: { app in

                                    Task {
                                        do {
                                            try await MyContent
                                                .delete(
                                                    path: Paths.Firestore
                                                        .appointments,
                                                    id: app.id
                                                )
                                            snackBarMessage = "Deleted"
                                        } catch {
                                            snackBarMessage =
                                                error.localizedDescription
                                        }
                                    }

                                }
                            )
                        }

                    }
                }

                //Accion del boton Float
            } action: {
                
                guard User.userId != nil else {
                    showRegistrationDialog = true
                    return

                }

                let date = Date.now.midnigt.toISO8601String

                let appointment = Appointment(
                    id: UUID().uuidString,
                    timeBlock: "",
                    course: "",
                    name: theUser!.name,
                    surname: theUser!.surname,
                    userId: User.userId!,
                    date: date,
                    timestamp: Date.now.timeIntervalSince1970 * 1000
                )
                appointments.append(appointment)
            }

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
        .onAppear {
            Task {

                do {
                    courses = try await MyContent.load(
                        path: Paths.Firestore.courses
                    )

                    timeBlocks = try await MyContent.load(
                        path: Paths.Firestore.timeBlocks
                    )

                    timeBlocks.sort(using: KeyPathComparator(\.block))

                    //Cargamos las citas
                    appointments = try await MyContent.load(
                        path: Paths.Firestore.appointments,
                        filter: Filter.whereField(
                            "userId",
                            isEqualTo: User.userId!
                        )
                    )
                } catch {
                    print(error)
                }
            }

        }
    }
}

#Preview {
    ScheduleScreen()
}
