//
//  CoursesAppointments.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 8/6/26.
//

import SwiftUI

struct CoursesAppointments: View {

    @State private var courses: [Course] = []
    @State private var allAppointments: [Appointment] = []
    @State private var foundAppointments: [Appointment] = []
    @State private var selectedCourse: Course? = nil
    @State private var selectedDate: Date = Date.now

    private func findAppointments() -> [Appointment] {
        if selectedCourse == nil {
            return allAppointments
        } else {

            return allAppointments.filter {
                appointment in

                let c = selectedCourse?.course
                let d = selectedDate.midnigt
                let c2 = appointment.course
                let d2 = appointment.date.toISO8601Date

                let r = c == c2 && d == d2

                return r
            }

        }
    }

    var body: some View {
        ScrollView {

            DatePicker(
                "Fecha",
                selection: $selectedDate,
                displayedComponents: [.date]
            )

            Picker("Courses", selection: $selectedCourse) {
                ForEach(courses, id: \.id) { course in
                    Text(course.course)
                        .tag(course as Course?)
                }
            }

            LazyVStack {
                ForEach(foundAppointments, id: \.self) {
                    appointment in
                    AppointmentCard(appointment)

                }

            }
        }
        .task {
            do {
                //Cargamos los cursos
                let c: [Course] = try await MyContent.load(
                    path: Paths.Firestore.courses
                )
                courses = c

                if let first = c.first {
                    selectedCourse = first
                }

                //Cargamos las citas
                let a: [Appointment] = try await MyContent.load(
                    path: Paths.Firestore.appointments
                )

                allAppointments = a

                foundAppointments = findAppointments()

            } catch {
                print(error)
            }

        }
        .onChange(of: selectedDate) {
            a,
            b in

            foundAppointments = findAppointments()
            print(foundAppointments)

        }
    }
}

#Preview {
    CoursesAppointments()
}
