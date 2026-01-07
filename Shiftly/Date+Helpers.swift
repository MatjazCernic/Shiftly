//
//  Date+Helpers.swift
//  Shiftly
//
//  Created by Matjaž Černic on 6. 1. 26.
//
import Foundation

extension Date {

    func startOfMonth() -> Date {
        Calendar.current.date(
            from: Calendar.current.dateComponents([.year, .month], from: self)
        )!
    }

    func daysInMonth() -> [Date] {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: self)!
        let start = startOfMonth()

        return range.compactMap {
            calendar.date(byAdding: .day, value: $0 - 1, to: start)
        }
    }
}
