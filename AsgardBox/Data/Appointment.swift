//
//  Appointment.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import Foundation

struct Appointment: Codable & Identifiable & Hashable {
    var id: String
    var timeBlock: String
    var course: String
    var name: String
    var surname: String
    var userId: String
    var date: String
    var timestamp: Double
}
