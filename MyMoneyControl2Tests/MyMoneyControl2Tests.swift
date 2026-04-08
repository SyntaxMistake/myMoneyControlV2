//
//  MyMoneyControl2Tests.swift
//  MyMoneyControl2Tests
//
//  Created by Jose Barahona on 04/08/26.
//

import Testing
@testable import MyMoneyControl2

@Test func exampleCalculation() async throws {
    let budget = BudgetData(
        salary: 1000, food: 200, transport: 100,
        studies: 50, entertainment: 50, services: 100,
        others: 50, savingGoal: 200
    )
    let calc = await BudgetCalculator()
    #expect(calc.totalExpenses(data: budget) == 550)
    #expect(calc.remainingBalance(data: budget) == 450)
}
