//
//  DayDetailsView.swift
//  Vacas
//
//  Created by Igor Blinnikov on 02.01.2022.
//

import SwiftUI

/// Hosts the calendar and the records of the selected day in a single `List`,
/// so there is one scroll and records get the system swipe actions.
struct DayDetailsView<Header: View>: View {
  let day: Date
  var records: [ScheduleRecord]
  let showsRecords: Bool
  let header: () -> Header

  @State private var hiddenRecords = Set<UUID>()
  @State private var addRecordFormShown = false
  /// Changes on every opening of the add form, so it always starts with a clean draft.
  @State private var addFormID = UUID()
  @EnvironmentObject private var store: ScheduleRecordsStore

  private let canAdd = true

  init(
    day: Date,
    records: [ScheduleRecord],
    showsRecords: Bool,
    @ViewBuilder header: @escaping () -> Header
  ) {
    self.day = day
    self.records = records
    self.showsRecords = showsRecords
    self.header = header
  }

  private func isRecordHidden(_ record: ScheduleRecord) -> Bool {
    hiddenRecords.contains(record.id)
  }

  private func hideRecord(_ record: ScheduleRecord) {
    hiddenRecords.insert(record.id)
  }

  var body: some View {
    List {
      header()
        .listRowInsets(EdgeInsets())
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)

      if showsRecords {
        recordsHeader
          .listRowInsets(EdgeInsets(top: 24, leading: 16, bottom: 8, trailing: 16))
          .listRowSeparator(.hidden)
          .listRowBackground(Color.clear)

        if canAdd && addRecordFormShown {
          AddScheduleRecordView(day: day) { record in
            Task {
              await store.add(record)
              addRecordFormShown = false
            }
          } onDismiss: {
            addRecordFormShown = false
          }
          .id(addFormID)
          .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
          .listRowSeparator(.hidden)
          .listRowBackground(Color.clear)
        }

        if records.isEmpty {
          Text("No records for the day")
            .foregroundColor(.secondary)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
        } else {
          ForEach(records) { record in
            if !isRecordHidden(record) {
              ScheduleRecordView(record: record, onDelete: delete)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                  Button(role: .destructive) {
                    delete(record)
                  } label: {
                    Label("Delete", systemImage: "trash")
                  }
                }
            }
          }
        }
      }
    }
    .listStyle(.plain)
  }

  private var recordsHeader: some View {
    HStack(alignment: .center) {
      Text("Records")
        .font(.title2.bold())
        .frame(maxWidth: .infinity, alignment: .leading)

      if canAdd && !addRecordFormShown {
        Button {
          withAnimation {
            addFormID = UUID()
            addRecordFormShown = true
          }
        } label: {
          Image(systemName: "plus.circle")
        }
        .buttonStyle(.borderless)
      }
    }
  }

  private func delete(_ record: ScheduleRecord) {
    withAnimation {
      hideRecord(record)
    }

    Task {
      // Optimistic removal
      await store.remove(record)
    }
  }
}

struct DayDetailsView_Previews: PreviewProvider {
  static var previews: some View {
    let store = ScheduleRecordsStore(named: "Preview")
    DayDetailsView(day: Date(), records: store.first(3), showsRecords: true) {
      Text("Calendar placeholder")
    }
    .environmentObject(store)
  }
}
