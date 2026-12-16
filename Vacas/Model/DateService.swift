//
//  DateService.swift
//  Vacas
//
//  Created by Igor Blinnikov on 01.03.2022.
//

import Foundation

struct DateService {
  func getToday() -> Date {
    return Date()
  }
  
  var firstDayOfCurrentyear: Date {
    let year = Calendar.current.component(.year, from: Date())
    return Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1))!
  }
  
  func firstDay(of year: Int) -> Date {
    return Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1))!
  }
  
  func workingDays(between start: Date, and end: Date, excluding excludedDays: Set<Date> = []) -> Int {
    guard start < end else { return 0 }
    let calendar = Calendar.current
    let excluded = Set(excludedDays.map { calendar.startOfDay(for: $0) })

    var workingDays = 0
    var date = start
    repeat {
      let day = calendar.startOfDay(for: date)
      if !calendar.isDateInWeekend(day) && !excluded.contains(day) {
        workingDays += 1
      }
      date = calendar.date(byAdding: .day, value: 1, to: date)!
    } while date < end

    return workingDays
  }

  func months(from start: Date, to end: Date) -> Int {
    let calendar = Calendar.current
    return calendar.dateComponents(
      [.month],
      from: calendar.startOfDay(for: start),
      to: calendar.startOfDay(for: end)
    ).month ?? 0
  }

  func isInCurrentYear(_ date: Date) -> Bool {
    let calendar = Calendar.current
    return calendar.component(.year, from: date) == calendar.component(.year, from: getToday())
  }

  var workingDaysThisYear: Int {
    workingDays(between: firstDayOfCurrentyear, and: Date())
  }
}
