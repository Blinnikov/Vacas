//
//  StatisticsView.swift
//  Vacas
//
//  Created by Igor Blinnikov on 14.03.2022.
//

import SwiftUI

struct StatisticsView: View {
  @Environment(StatisticsViewModel.self) private var statistics
  
  var body: some View {
    GeometryReader { proxy in
      ZStack {
        statisticsLayer()
        circlesLayer(in: proxy.size)
      }
    }
  }
  
  private func circlesLayer(in size: CGSize) -> some View {
    let CircleRatio = 0.8
    let CircleFontSize: CGFloat = CircleRatio * 100 + 10
    let frameWidth = CircleRatio * size.width
    
    // MARK: - Outer circle vars
    let VacationsColor = Color.green
    let vacationsProgress = CGFloat(statistics.vacationDaysLeftThisYear) / CGFloat(statistics.totalVacationDaysPerYear)
    
    // MARK: - Inner circle vars
    let DaysOffCircleColor = Color.pink
    let daysOffCircleShown = statistics.daysOffTaken > 0
    let daysOffProgress = CGFloat (statistics.daysOffTaken) / CGFloat(statistics.MaximumDaysOffAllowed)
    
    return ZStack {
      // TODO: Add animation for circle rotation onAppear
      TimeOffProgressCircle(color: VacationsColor, progress: vacationsProgress)
      
      TimeOffProgressCircle(color: DaysOffCircleColor, progress: daysOffProgress)
        .opacity(daysOffCircleShown ? 1 : 0)
        .padding(32)
      
      HStack(alignment: .firstTextBaseline) {
        Text(verbatim: "\(statistics.vacationDaysLeftThisYear)")
          .foregroundColor(VacationsColor)
          .font(.system(size: CircleFontSize))
        Text(verbatim: " / \(statistics.totalVacationDaysPerYear)")
          .foregroundColor(VacationsColor)
      }
    }
    .frame(width: frameWidth, height: frameWidth)
  }
  
  private func statisticsLayer() -> some View {
    VStack {
      Spacer()
      HStack {
        Spacer()
        // TODO: Make some cool representative start screen
        Text("Statistics")
          .font(.title)
          .padding(.horizontal)
          .padding(.bottom, 2)
      }
      
      Group {
        listItem(title: "Working days this year", statistics.workingDaysThisYear)
        
        listItem(title: "Vacation days gained", statistics.vacationDaysGained)
        
        listItem(title: "Vacation days spent this year", statistics.vacationDaysSpentThisYear)
        
        listItem(title: "Vacation days left this year", statistics.vacationDaysLeftThisYear)
        
        listItem(title: "Days off taken", statistics.daysOffTaken)
      }
      
      Divider()
    }
  }
  
  func listItem(title: LocalizedStringKey, _ amount: Int) -> some View {
    HStack {
      Spacer()
      Text(title).font(.footnote)
      Text(verbatim: "\(amount)").font(.footnote).foregroundColor(.gray)
    }
    .padding(.horizontal)
  }
}

struct DeveloperInfoView_Previews: PreviewProvider {
  static var previews: some View {
    let settingsStore = SettingsStore(named: "Preview")
    let recordsStore = ScheduleRecordsStore(named: "Preview")
    let statistics = StatisticsViewModel(with: settingsStore, and: recordsStore)
    StatisticsView()
      .environment(statistics)
  }
}
