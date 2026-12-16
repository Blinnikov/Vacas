//
//  ScheduleRecord.TestData.swift
//  Vacas
//
//  Created by Igor Blinnikov on 09.04.2022.
//

import Foundation

extension ScheduleRecord {
  static func loadInitialData(for year: Int, includeTestData: Bool = false) -> [ScheduleRecord] {
    var result = nationalHolidays(for: year)

    // Test data is not bound to a particular year and must never be seeded into the app itself.
    if includeTestData {
      result += vacations + forTesting
    }

    return result
  }

  /// Public holidays for the given year.
  ///
  /// Contains the fixed dates plus a simple rule: a holiday that falls on a weekend
  /// moves to the next free weekday. Official government transfers may differ from
  /// this rule, so a real data source is still needed for exact calendars.
  static func nationalHolidays(for year: Int) -> [ScheduleRecord] {
    let calendar = Calendar.current
    var usedDays = Set<Date>()
    var records: [ScheduleRecord] = []

    func add(_ date: Date, _ kind: HolidayKind) {
      let day = calendar.startOfDay(for: date)
      guard usedDays.insert(day).inserted else { return }
      records.append(ScheduleRecord(title: kind.title, date: day, type: .timeOff(.holiday)))
    }

    // New Year holidays: January 1–8
    for day in 1...8 {
      let date = calendar.date(from: DateComponents(year: year, month: 1, day: day))!
      let kind: HolidayKind = day == 1 ? .newYear : (day == 7 ? .orthodoxChristmas : .newYearHoliday)
      add(date, kind)
    }

    let fixedHolidays: [(month: Int, day: Int, kind: HolidayKind)] = [
      (2, 23, .defenderOfTheFatherland),
      (3, 8, .internationalWomenDay),
      (5, 1, .springAndLaborDay),
      (5, 9, .victoryDay),
      (6, 12, .russiaDay),
      (11, 4, .unityDay),
    ]

    for holiday in fixedHolidays {
      let date = calendar.date(from: DateComponents(year: year, month: holiday.month, day: holiday.day))!
      add(date, holiday.kind)

      guard calendar.isDateInWeekend(date) else { continue }

      var shifted = date
      repeat {
        shifted = calendar.date(byAdding: .day, value: 1, to: shifted)!
      } while calendar.isDateInWeekend(shifted) || usedDays.contains(calendar.startOfDay(for: shifted))
      add(shifted, .publicHoliday)
    }

    return records.sorted { $0.date < $1.date }
  }

  private enum HolidayKind {
    case newYear
    case newYearHoliday
    case orthodoxChristmas
    case defenderOfTheFatherland
    case internationalWomenDay
    case springAndLaborDay
    case victoryDay
    case russiaDay
    case unityDay
    case publicHoliday

    var title: String {
      switch self {
      case .newYear:
        return String(localized: "New Year's Day")
      case .newYearHoliday:
        return String(localized: "New Year Holiday")
      case .orthodoxChristmas:
        return String(localized: "Orthodox Christmas Day")
      case .defenderOfTheFatherland:
        return String(localized: "Defender of the Fatherland Day")
      case .internationalWomenDay:
        return String(localized: "International Women's Day")
      case .springAndLaborDay:
        return String(localized: "Spring and Labor Day")
      case .victoryDay:
        return String(localized: "Victory Day")
      case .russiaDay:
        return String(localized: "Russia Day")
      case .unityDay:
        return String(localized: "Unity Day")
      case .publicHoliday:
        return String(localized: "Public Holiday")
      }
    }
  }

  private static let vacations = [
    ScheduleRecord(title: "Vacation", date: Date.from("2022-03-08"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Vacation", date: Date.from("2022-03-09"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Vacation", date: Date.from("2022-03-10"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Vacation", date: Date.from("2022-03-11"), type: .timeOff(.vacation)),
  ]

  private static let forTesting = [
    ScheduleRecord(title: "Emirates flight", date: Date.from("2022-01-02"), type: .timeOff(.vacation)),

    ScheduleRecord(title: "Test 01", date: Date.from("2022-03-31"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Test 02", date: Date.from("2022-03-31"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Test 03", date: Date.from("2022-03-31"), type: .timeOff(.vacation)),

    ScheduleRecord(title: "Show more test 01", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Show more test 02", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Show more test 03", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Show more test 04", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Show more test 05", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Show more test 06", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
    ScheduleRecord(title: "Show more test 07", date: Date.from("2022-05-03"), type: .timeOff(.vacation)),
  ]
}
