class BudgetCalculator {
    
    func totalExpenses(data: BudgetData) -> Double {
        return data.food + data.transport + data.studies + data.entertainment + data.services + data.others
    }
    //Suma todos los gastos ingresados por el usuario.
    
    func remainingBalance(data: BudgetData) -> Double {
        return data.salary - totalExpenses(data: data)
    }
    //Calcula cuánto dinero le queda al usuario después de restar todos sus gastos.
    
    func expensePercentage(data: BudgetData) -> Double {
        if data.salary == 0 {
            return 0
        }
        return (totalExpenses(data: data) / data.salary) * 100
    }
    //Calcula qué porcentaje del salario se está usando en gastos.
    
    func savingPercentage(data: BudgetData) -> Double {
        if data.salary == 0 {
            return 0
        }
        return (remainingBalance(data: data) / data.salary) * 100
    }
    //Calcula qué porcentaje del salario queda libre después de pagar gastos.
}