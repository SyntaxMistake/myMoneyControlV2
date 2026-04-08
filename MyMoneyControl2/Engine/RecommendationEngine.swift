class RecommendationEngine {
    
    func getRecommendation(data: BudgetData, remainingBalance: Double, expensePercentage: Double) -> String {
        
        if remainingBalance < 0 {
            return "Advertencia: Tus gastos superan tu salario."
        } else if remainingBalance < data.savingGoal {
            return "Precaución: No estás alcanzando tu meta de ahorro."
        } else if expensePercentage >= 80 {
            return "Recomendación: Tus gastos son muy altos. Considera reducir gastos innecesarios."
        } else {
            return "¡Excelente! Tu presupuesto está equilibrado."
        }
    }
}