//
//  ScheduleRecordsStore.swift
//  Vacas
//
//  Created by Igor Blinnikov on 14.04.2022.
//

import Foundation
import Observation

@Observable
class ScheduleRecordsStore {
  let name: String

  private var records = [ScheduleRecord]() {
    didSet {
      storeInUserDefaults()
    }
  }
  
  private var userDefaultsKey: String {
    "ScheduleRecordsStore:" + name
  }

  private var dismissedHolidaysKey: String {
    userDefaultsKey + ":dismissedHolidays"
  }

  /// Holidays the user deleted explicitly: they must not be seeded again.
  private var dismissedHolidayDays = Set<Date>()

  private func storeInUserDefaults() {
    UserDefaults.standard.set(try? JSONEncoder().encode(records), forKey: userDefaultsKey)
    print("Saved records in UserDefaults")
  }
  
  private func restoreFromUserDefaults() {
    if let jsonData = UserDefaults.standard.data(forKey: userDefaultsKey),
       let decodedRecords = try? JSONDecoder().decode([ScheduleRecord].self, from: jsonData) {
      records = decodedRecords
    }
  }

  private func restoreDismissedHolidays() {
    guard let data = UserDefaults.standard.data(forKey: dismissedHolidaysKey),
          let days = try? JSONDecoder().decode([Date].self, from: data) else { return }
    let calendar = Calendar.current
    dismissedHolidayDays = Set(days.map { calendar.startOfDay(for: $0) })
  }

  private func storeDismissedHolidays() {
    UserDefaults.standard.set(try? JSONEncoder().encode(Array(dismissedHolidayDays)), forKey: dismissedHolidaysKey)
  }

  private func dismiss(_ record: ScheduleRecord) {
    guard record.type == .timeOff(.holiday) else { return }
    dismissedHolidayDays.insert(Calendar.current.startOfDay(for: record.date))
    storeDismissedHolidays()
  }
  
  init(named name: String, includeTestData: Bool = false) {
    self.name = name
    restoreFromUserDefaults()
    restoreDismissedHolidays()

    let calendar = Calendar.current
    let currentYear = calendar.component(.year, from: Date())

    if records.isEmpty {
      print("using built-in records")
      records = ScheduleRecord.loadInitialData(for: currentYear, includeTestData: includeTestData)
        .filter { record in
          record.type != .timeOff(.holiday) || !dismissedHolidayDays.contains(calendar.startOfDay(for: record.date))
        }
    } else {
      print("successfully loaded records from UserDefaults: \(records)")
      addMissingHolidays(for: currentYear)
    }
  }

  /// Existing stores keep their records, but holidays of the current year must be up to date.
  private func addMissingHolidays(for year: Int) {
    let calendar = Calendar.current
    let existingDays = Set(
      records
        .filter { $0.type == .timeOff(.holiday) }
        .map { calendar.startOfDay(for: $0.date) }
    )
    let missing = ScheduleRecord.nationalHolidays(for: year)
      .filter { record in
        let day = calendar.startOfDay(for: record.date)
        return !existingDays.contains(day) && !dismissedHolidayDays.contains(day)
      }

    guard !missing.isEmpty else { return }
    records.append(contentsOf: missing)
  }
  
  func first() -> ScheduleRecord? {
    records.first
  }
  
  func first(_ amount: Int) -> [ScheduleRecord] {
    Array(records.prefix(amount))
  }
  
  func last() -> ScheduleRecord? {
    records.last
  }
  
  func last(_ amount: Int) -> [ScheduleRecord] {
    Array(records.suffix(amount))
  }
  
  func records(of type: ScheduleChangeType) -> [ScheduleRecord] {
    records.filter { record in
      record.type == type
    }
  }
  
  func records(for date: Date) -> [ScheduleRecord] {
    records.filter { record in
      record.date.inSameDayAs(date)
    }
  }

  func records(in year: Int) -> [ScheduleRecord] {
    let calendar = Calendar.current
    return records.filter { record in
      calendar.component(.year, from: record.date) == year
    }
  }

  @MainActor
  func add(_ record: ScheduleRecord) async {
    self.records.append(record)
  }
  
  @MainActor
  @discardableResult
  func remove(_ record: ScheduleRecord) async -> ScheduleRecord? {
    if let index = self.records.firstIndex(where: { r in r.id == record.id }) {
      let removed = self.records.remove(at: index)
      dismiss(removed)
      return removed
    }

    return nil
  }
}
