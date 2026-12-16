//
//  CalendarViewModel.swift
//  Vacas
//
//  Created by Igor Blinnikov on 29.03.2022.
//

import Observation
import SwiftUI

@Observable
class CalendarViewModel {
  private let settingsStore: SettingsStore

  init(with store: SettingsStore) {
    self.settingsStore = store
  }

  var selectionColor: Color {
    settingsStore.settings.color
  }
}
