//
//  CalendarViewModel.swift
//  Vacas
//
//  Created by Igor Blinnikov on 29.03.2022.
//

import Combine
import SwiftUI

class CalendarViewModel: ObservableObject {
  private var settingsStore: SettingsStore
  private var settingsCancellable: AnyCancellable?

  init(with store: SettingsStore) {
    self.settingsStore = store

    // NOTE: Nested `ObservableObject`s do not propagate changes on their own,
    // so resend them, just like `StatisticsViewModel` does.
    settingsCancellable = store.objectWillChange.sink { [weak self] _ in
      self?.objectWillChange.send()
    }
  }

  var selectionColor: Color {
    settingsStore.settings.color
  }
}
