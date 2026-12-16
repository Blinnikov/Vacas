//
//  SettingsView.swift
//  Vacas
//
//  Created by Igor Blinnikov on 27.12.2021.
//

import SwiftUI

struct SettingsView: View {
  @Environment(SettingsStore.self) private var settingsStore

  @State var appearance: Int = 2
  @State var hireDate: Date = Date(timeIntervalSince1970: 0)

  var body: some View {
    NavigationView {
      Form {
        appearanceSection
        dayAmountSection
        datesSection
      }
      .navigationTitle("Settings")
    }
  }

  var appearanceSection: some View {
    let store = Bindable(settingsStore)

    return Section(header: Text("Appearance")) {
      Picker("Appearance", selection: store.settings.appearance) {
        Text("Light").tag(Appearance.light)
        Text("Dark").tag(Appearance.dark)
        Text("System").tag(Appearance.system)
      }
      .pickerStyle(SegmentedPickerStyle())

      ColorPicker("Tint color", selection: store.settings.color)

      HStack {
        Text("Default colors")
        Spacer()

        ForEach([Color.bloodOrange, Color.plum, Color.peach], id: \.self) { color in
          Image(systemName: "circle.fill").foregroundColor(color)
            .onTapGesture {
              settingsStore.setTintColor(color)
            }
        }
      }
    }
  }

  var datesSection: some View {
    let store = Bindable(settingsStore)

    return Section(header: Text("Dates")) {
      DatePicker("Hire date", selection: store.settings.hireDate, displayedComponents: .date)
    }
  }

  var dayAmountSection: some View {
    let store = Bindable(settingsStore)

    return Section(header: Text("Vacation days per year")) {
      Stepper("Base days: \(settingsStore.settings.vacationDaysAmount)", value: store.settings.vacationDaysAmount, in: 7...40)
      VStack {
        Stepper("Extra days: \(settingsStore.settings.extraVacationDaysAmount)", value: store.settings.extraVacationDaysAmount, in: 0...7)
        HStack {
          Text("Extra days amount that can be compensated")
            .font(.caption2)
            .foregroundColor(.gray)
          Spacer()
        }
      }
    }
  }

  var calendarServiceSection: some View {
    Text("Service to fetch holidays from") // CoppClark?
  }
}

struct SettingsView_Previews: PreviewProvider {
  static var previews: some View {
    SettingsView()
      .environment(SettingsStore(named: "Preview"))
  }
}
