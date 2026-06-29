//
//  Units.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import Foundation

enum UnitsType {
    case metric
    case english
}

struct Units {

    var type: UnitsType
    var weight: String {
        switch type {
        case .metric:
            return "Kg"
        case .english:
            return "lbs"
        }
    }

    var height: String {
        switch type {
        case .metric:
            return "cm"
        case .english:
            return "feet"
        }
    }

    init(type: UnitsType) {
        self.type = type
    }

}
