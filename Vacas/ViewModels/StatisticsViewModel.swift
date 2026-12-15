//
//  StatisticsViewModel.swift
//  Vacas
//
//  Created by Igor Blinnikov on 21.03.2022.
//

import SwiftUI
import Combine

class StatisticsViewModel: ObservableObject {
  @Published private var settingsStore: SettingsStore
  @Published private var recordsStore: ScheduleRecordsStore
  private let dateService = DateService()
  
  var settingsCancellable: AnyCancellable? = nil
  var recordsCancellable: AnyCancellable? = nil
  
  let MaximumDaysOffAllowed = 10
  
  init(with settingStore: SettingsStore, and recordsStore: ScheduleRecordsStore) {
    self.settingsStore = settingStore
    self.recordsStore = recordsStore
    
    // NOTE: It's a hack to make nested `ObservableObject`s work.
    // It just subscribes to nested object change event and rethrows updates further.
    // Thanks to https://stackoverflow.com/questions/58406287/how-to-tell-swiftui-views-to-bind-to-nested-observableobjects
    settingsCancellable = settingStore.objectWillChange.sink { [weak self] (_) in
      self?.objectWillChange.send()
    }
    
    recordsCancellable = recordsStore.objectWillChange.sink { [weak self] (_) in
      self?.objectWillChange.send()
    }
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
