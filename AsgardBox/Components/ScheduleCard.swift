//
//  ScheduleScreen.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import FirebaseFirestore
import SwiftUI

struct ScheduleCard: View {

    var courses: [Course] = []
    var timeBlocks: [TimeBlock]
    var save: (Appointment) -> Void
    var delete: (Appointment) -> Void

    @State var appointment: Appointment
    @State private var selectedTimeBlock: TimeBlock
    @State private var selectedCourse: Course
    @State private var selectableTimeBlocks: [TimeBlock]
    @State private var selectedDate: Date

    // Initializer with Binding<Appointment>
    // Properties must be initialized before using self
    init(
        courses: [Course],
        timeBlocks: [TimeBlock],
        appointment: Appointment,
        save: @escaping (Appointment) -> Void,
        delete: @escaping (Appointment) -> Void,

    ) {

        self.courses = courses
        self.timeBlocks = timeBlocks
        self.save = save
        self.delete = delete
        self._appointment = State(initialValue: appointment)

        self._selectedCourse = State(
            initialValue: courses.first(where: {
                $0.course == appointment.course
            }) ?? courses.first!
        )

        self._selectedTimeBlock = State(
            initialValue: timeBlocks.first(where: {
                $0.block == appointment.timeBlock
            }) ?? timeBlocks.first!
        )

        self._selectableTimeBlocks = State(initialValue: timeBlocks)
        self._selectedDate = State(
            initialValue: ISO8601DateFormatter().date(from: appointment.date)!
        )

    }

    var body: some View {

        Card {

            //Seleccionamos la fecha

            DatePicker(selection: $selectedDate, displayedComponents: [.date]) {
                Text("Select date")
            }

            //Seleccionar el curso
            Picker("Course", selection: $selectedCourse) {
                ForEach(courses, id: \.self) { course in
                    Text(course.course).tag(course.course)
                }
            }

            .frame(maxWidth: .infinity)
            .onChange(of: selectedCourse) {
                oldCourse,
                newCourse in

                //Removemos los time blocks anteriores
                selectableTimeBlocks.removeAll()

                //Cargamos solo lo que corresponde con este curso
                selectableTimeBlocks.append(
                    contentsOf: timeBlocks.filter {
                        $0.course == newCourse.course
                    }
                )

            }  // del picker

            Picker("Time block", selection: $selectedTimeBlock) {
                ForEach(selectableTimeBlocks, id: \.self) { tb in
                    Text(tb.block)
                        .tag(tb.id)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .frame(maxWidth: .infinity)

            HStack {

                Button(
                    "Delete",
                    systemImage: "document.on.trash",
                    role: .destructive
                ) {
                    delete(appointment)
                }

                Spacer()

                Button("Save", systemImage: "square.and.arrow.down") {
                    self.appointment.date =
                        selectedDate.ISO8601Format()
                    self.appointment.course = selectedCourse.course
                    self.appointment.timeBlock = selectedTimeBlock.block
                    save(appointment)
                }

            }

        }
        .pickerStyle(.menu)
        .padding()

    }
}

#Preview {
    let course = Course(id: "1", course: "Crossfit", maxStudents: 20)
    let timeBlock = TimeBlock(
        id: "1",
        block: "07pm - 08 pm",
        course: "Crossfit"
    )

    let appointment = Appointment(
        id: "String",
        timeBlock: "07pm - 08 pm",
        course: "Crossfit",
        name: "Aldo",
        surname: "Dell",
        userId: "1",
        date: "2026-05-31T04:00:00Z",
        timestamp: 1000 * 365 * 50
    )
    ScheduleCard(
        courses: [course],
        timeBlocks: [timeBlock],
        appointment: appointment,
        save: { _ in },
        delete: { _ in }
    )

}
