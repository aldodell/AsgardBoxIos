//
//  TimeBlock.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import Foundation

struct TimeBlock: Codable & Identifiable & Hashable {
    var id: String
    var block: String
    var course: String
}
