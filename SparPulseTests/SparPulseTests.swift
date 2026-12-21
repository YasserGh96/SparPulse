import Foundation
import Testing
@testable import SparPulse

@MainActor
struct SavingsGoalTests {
    @Test func progressStaysWithinBounds() {
        var goal = SavingsGoal(name: "Travel", targetAmount: 0)
        #expect(goal.progress == 0)
        goal.targetAmount = 100
        goal.currentAmount = 120
        #expect(goal.progress == 1)
        #expect(goal.remainingAmount == 0)
    }
}
