//
//  DateTools.swift
//  AsgardBox
//
//  Created by Aldo Dell Uomini on 2/5/26.
//

import Foundation

extension Date {
    var midnigt: Date {
        return Calendar.current.startOfDay(for: self)
    }

    var toISO8601String: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        let s = formatter.string(from: self)
        print(s)
        return s
    }

    var venezuelanFormatString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: self)
    }

}

extension String {
    var toISO8601Date: Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        let d = formatter.date(from: self)
        return d
    }
}

struct DateTools {

    static func doubleToDate(double: Double) -> Date {
        return Date(timeIntervalSince1970: double)
    }
}
