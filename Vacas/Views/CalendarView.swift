//
//  CalendarView.swift
//  Vacas
//
//  Created by Igor Blinnikov on 27.12.2021.
//

import SwiftUI

struct CalendarView: View {
  @State private var selection = Date()
  @State private var visibleDate = Date()
  
  @EnvironmentObject var viewModel: CalendarViewModel
  @EnvironmentObject private var store: ScheduleRecordsStore
  private let today = Date()
  
  var body: some View {
    DayDetailsView(
      day: selection,
      records: store.records(for: selection),
      showsRecords: visibleDate.monthsOffset(from: selection) == 0
    ) {
      CalendarDatePicker(selection: $selection, visibleDate: $visibleDate) { dayItem in
        CardView(dayItem: dayItem)
          .background(
            Capsule()
              .fill(viewModel.selectionColor)
              .padding(.horizontal, 8)
              .opacity(dayItem.date != nil && dayItem.date!.inSameDayAs(selection) ? 1 : 0)
          )
      }
      .padding(.vertical)
    }
  }
  
  func CardView(dayItem: DayItem) -> some View {
    VStack {
      if let date = dayItem.date {
        let day = dayItem.number

          Text(day, format: .number)
          .font(.title3.bold())
          .foregroundColor(date.inSameDayAs(selection) ? .white : .primary)
          .frame(maxWidth: .infinity)
          .overlay {
            if date.inSameDayAs(today) && !date.inSameDayAs(selection) {
              Circle()
                .stroke(viewModel.selectionColor, lineWidth: 2)
                .frame(width: DrawingConstants.selectedDayFrameWidth,
                       height: DrawingConstants.selectedDayFrameWidth)
            }
          }
        
        Spacer()
        
        let records = store.records(for: date)
        if !records.isEmpty {
          Markers(records: records)
        }
      }
    }
    .padding(.vertical, 8)
    .frame(height: 60, alignment: .top)
  }
  
  struct DrawingConstants {
    static let selectedDayFrameWidth: CGFloat = 38
  }
}

struct CalendarView_Previews: PreviewProvider {
  static var previews: some View {
    let viewModel = CalendarViewModel(with: SettingsStore(named: "Preview"))
    let store = ScheduleRecordsStore(named: "Preview")
    CalendarView()
      .environmentObject(viewModel)
      .environmentObject(store)
  }
}
