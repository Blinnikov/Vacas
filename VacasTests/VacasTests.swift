//
//  VacasTests.swift
//  VacasTests
//
//  Created by Igor Blinnikov on 01.03.2022.
//

import XCTest
@testable import Vacas

class VacasTests: XCTestCase {
  let dateService = DateService()
  
  func testGetToday() {
    let today = Date()

    XCTAssertTrue(dateService.getToday().inSameDayAs(today))
  }

  func testFirstDayOfCurrentYear() {
    let day = dateService.firstDayOfCurrentyear
    let calendar = Calendar.current

    XCTAssertEqual(calendar.component(.year, from: day), calendar.component(.year, from: Date()))
    XCTAssertEqual(calendar.component(.month, from: day), 1)
    XCTAssertEqual(calendar.component(.day, from: day), 1)
  }

  func testFirstDayOf2021() {
    let day = dateService.firstDay(of: 2021)
    XCTAssertEqual(day, Date.from("2021-01-01"))
  }

  func testFirstDayOf2022() {
    let day = dateService.firstDay(of: 2022)
    XCTAssertEqual(day, Date.from("2022-01-01"))
  }
  
  func testWorkingDaysCount() {
    let march1 = Date.from("2022-03-01")
    let march8 = Date.from("2022-03-08")
    
    let count = dateService.workingDays(between: march1, and: march8)
    XCTAssertEqual(count, 5)
  }
  
  func testWorkingDaysCountThisYearMusyBeGreaterThanZero() {
    let count = dateService.workingDaysThisYear
    XCTAssertGreaterThan(count, 0)
  }
  
  func testWorkingDaysCountIsCorrect() {
    let count1 = dateService.workingDaysThisYear
    let count2 = dateService.workingDays(between: dateService.firstDayOfCurrentyear, and: Date())
    XCTAssertEqual(count1, count2)
  }

  func testWorkingDaysExcludingHolidays() {
    let march1 = Date.from("2022-03-01")
    let march8 = Date.from("2022-03-08")
    let holidays: Set<Date> = [Date.from("2022-03-07")]

    XCTAssertEqual(dateService.workingDays(between: march1, and: march8, excluding: holidays), 4)
  }

  func testMonthsBetweenDates() {
    XCTAssertEqual(dateService.months(from: Date.from("2022-01-01"), to: Date.from("2022-01-31")), 0)
    XCTAssertEqual(dateService.months(from: Date.from("2022-01-01"), to: Date.from("2022-02-01")), 1)
    XCTAssertEqual(dateService.months(from: Date.from("2022-01-15"), to: Date.from("2022-03-14")), 1)
    XCTAssertEqual(dateService.months(from: Date.from("2022-01-15"), to: Date.from("2022-03-15")), 2)
  }
  
  func testMonthsDifferenceBetweenTwoDatesInTheSameMonth() {
    XCTAssertEqual(Date.from("2022-01-31").monthsOffset(from: Date.from("2022-01-01")), 0)
    XCTAssertEqual(Date.from("2022-01-01").monthsOffset(from: Date.from("2022-01-31")), 0)
    XCTAssertEqual(Date.from("2022-01-02").monthsOffset(from: Date.from("2022-01-01")), 0)
    XCTAssertEqual(Date.from("2022-01-31").monthsOffset(from: Date.from("2022-01-30")), 0)
  }
  
  func testMonthsDifferenceBetweenTwoDatesInDifferentMonths() {
    XCTAssertEqual(Date.from("2022-02-01").monthsOffset(from: Date.from("2022-01-31")), 1)
    XCTAssertEqual(Date.from("2022-01-31").monthsOffset(from: Date.from("2022-02-01")), -1)
    XCTAssertEqual(Date.from("2022-01-01").monthsOffset(from: Date.from("2022-12-31")), -11)
    XCTAssertEqual(Date.from("2022-01-01").monthsOffset(from: Date.from("2021-12-31")), 1)
    XCTAssertEqual(Date.from("2022-02-01").monthsOffset(from: Date.from("2022-01-01")), 1)
    XCTAssertEqual(Date.from("2022-03-01").monthsOffset(from: Date.from("2022-01-01")), 2)
  }

  func testNationalHolidaysForCurrentYear() {
    let year = Calendar.current.component(.year, from: Date())
    let holidays = ScheduleRecord.nationalHolidays(for: year)

    XCTAssertFalse(holidays.isEmpty)
    XCTAssertTrue(holidays.allSatisfy { Calendar.current.component(.year, from: $0.date) == year })
  }

  func testHolidayOnWeekendMovesToWeekday() {
    // 8 March 2026 is Sunday, so Monday 9 March must be a day off
    let holidays = ScheduleRecord.nationalHolidays(for: 2026)
    let days = holidays.map { Calendar.current.startOfDay(for: $0.date) }

    XCTAssertTrue(days.contains(Date.from("2026-03-09")))
    XCTAssertEqual(days.count, Set(days).count)
  }
}
