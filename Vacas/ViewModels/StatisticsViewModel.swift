//
//  StatisticsViewModel.swift
//  Vacas
//
//  Created by Igor Blinnikov on 21.03.2022.
//

import Foundation
import Observation

@Observable
class StatisticsViewModel {
  private let settingsStore: SettingsStore
  private let recordsStore: ScheduleRecordsStore
  private let dateService = DateService()

  let MaximumDaysOffAllowed = 10

  init(with settingStore: SettingsStore, and recordsStore: ScheduleRecordsStore) {
    self.settingsStore = settingStore
    self.recordsStore = recordsStore
  }
  
  var totalVacationDaysPerYear: Int {
    settingsStore.settings.vacationDaysAmount + settingsStore.settings.extraVacationDaysAmount
  }
  
  var vacationDaysSpentThisYear: Int {
    timeOffRecords(of: .vacation).count
  }

  var vacationDaysLeftThisYear: Int {
    totalVacationDaysPerYear - vacationDaysSpentThisYear
  }

  var vacationDaysGained: Int {
    let today = dateService.getToday()
    let accrualStart = max(settingsStore.settings.hireDate, dateService.firstDayOfCurrentyear)
    guard accrualStart < today else { return 0 }

    let monthsWorked = dateService.months(from: accrualStart, to: today)
    let gained = Int(floor(Double(totalVacationDaysPerYear) * Double(monthsWorked) / 12.0))
    return min(gained, totalVacationDaysPerYear)
  }

  var workingDaysThisYear: Int {
    dateService.workingDays(
      between: dateService.firstDayOfCurrentyear,
      and: dateService.getToday(),
      excluding: nonWorkingDaysThisYear
    )
  }

  var daysOffTaken: Int {
    timeOffRecords(of: .personalTime).count
  }

  // MARK: - Helpers

  private var nonWorkingDaysThisYear: Set<Date> {
    let currentYear = Calendar.current.component(.year, from: dateService.getToday())
    return Set(recordsStore.records(in: currentYear).filter { $0.type.isTimeOff }.map { $0.date })
  }

  private func timeOffRecords(of type: TimeOffType) -> [ScheduleRecord] {
    recordsStore.records(of: ScheduleChangeType.timeOff(type))
      .filter { dateService.isInCurrentYear($0.date) }
  }
}
