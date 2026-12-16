//
//  RecordView.swift
//  Vacas
//
//  Created by Igor Blinnikov on 02.01.2022.
//

import SwiftUI

struct ScheduleRecordView: View {
  let record: ScheduleRecord
  let onDelete: ((_ record: ScheduleRecord) -> Void)?
  @State private var confirmationShown = false
  
  init(record: ScheduleRecord, onDelete: ((ScheduleRecord) -> Void)?) {
    self.record = record
    self.onDelete = onDelete
  }
  
  init(record: ScheduleRecord) {
    self.record = record
    self.onDelete = nil
  }
  
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Text(record.date, style: .time)
        Spacer()

        if let onDelete {
          Button(role: .destructive) {
            confirmationShown = true
          } label: {
            Image(systemName: "trash")
              .imageScale(.medium)
              .frame(width: 28, height: 28)
              .contentShape(Rectangle())
          }
          .buttonStyle(.borderless)
          .tint(.red)
          .confirmationDialog(
            "Are you sure?",
            isPresented: $confirmationShown,
            titleVisibility: .visible
          ) {
            Button("Delete", role: .destructive) {
              onDelete(record)
            }
            Button("Cancel", role: .cancel) {}
          }
        }
      }

      Text(record.title)
        .font(.title2.bold())
    }
    .padding(.vertical, 10)
    .padding(.horizontal)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      record.backgroundColor
        .cornerRadius(10)
    )
  }
}

struct RecordView_Previews: PreviewProvider {
  static var previews: some View {
    let record = ScheduleRecord(title: "Vacation", date: Date(), type: .timeOff(.vacation))
    ScheduleRecordView(record: record, onDelete: { _ in })
  }
}
