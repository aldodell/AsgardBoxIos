//
//  AppointmentCard.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 8/6/26.
//

import SwiftUI

struct AppointmentCard: View {

    @State var appointment: Appointment
    @State private var date : String


    init(_ appointment: Appointment) {
        self.appointment = appointment
        let d = appointment.date.toISO8601Date ?? Date.now
        date = d.venezuelanFormatString
      
    }

    var body: some View {
        Card {
            VStack {
                Text("\(appointment.course)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(date)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(appointment.name) \(appointment.surname)")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(appointment.timeBlock)")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

        }

    }
}

#Preview {
    @Previewable @State var appointment = Appointment(
        id: "2",
        timeBlock: "07=8",
        course: "Crossfit",
        name: "Aldo",
        surname: "Dell",
        userId: "122",
        date: "2026-05-11T00:00:00Z",
        timestamp: 0
    )
    AppointmentCard(appointment)
        .padding()
}
