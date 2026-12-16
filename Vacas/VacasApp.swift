//
//  VacasApp.swift
//  Vacas
//
//  Created by Igor Blinnikov on 23.12.2021.
//

import SwiftUI

@main
struct VacasApp: App {
  @State private var settingsStore: SettingsStore
  @State private var scheduleRecordsStore: ScheduleRecordsStore
  @State private var statisticsViewModel: StatisticsViewModel
  @State private var calendarViewModel: CalendarViewModel

  init() {
    let settingsStore = SettingsStore(named: "Default")
    let recordsStore = ScheduleRecordsStore(named: "Default")

    self._settingsStore = State(initialValue: settingsStore)
    self._scheduleRecordsStore = State(initialValue: recordsStore)
    self._statisticsViewModel = State(initialValue: StatisticsViewModel(with: settingsStore, and: recordsStore))
    self._calendarViewModel = State(initialValue: CalendarViewModel(with: settingsStore))
  }

  var body: some Scene {
    WindowGroup {
      ContentView()
        .preferredColorScheme(settingsStore.settings.appearance.getColorScheme())
        .environment(settingsStore)
        .environment(scheduleRecordsStore)
        .environment(statisticsViewModel)
        .environment(calendarViewModel)
    }
  }
}
