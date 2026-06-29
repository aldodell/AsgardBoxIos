//
//  WorkoutPlansTemplates.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 3/5/26.
//

import Foundation


struct WorkoutPlansTemplate: Codable  & Hashable {
    //var id: String
    var userId: String
    var name_es: String
    var name_us: String
    var intensity: String
    var series: Int
    var repetitions: Int
    var timestamp: Double
    var routine : String
    //var days: [Bool]
}
