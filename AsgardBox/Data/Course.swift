//
//  Course.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import Foundation

struct Course: Codable & Identifiable & Hashable {
    var id : String
    var course: String
    var maxStudents: Int
}
