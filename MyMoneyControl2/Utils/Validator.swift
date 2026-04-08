struct Validator {
    
    static func isValidAmount(_ value: Double) -> Bool {
        return value >= 0
    }
    
    static func isSalaryGreaterThanZero(_ salary: Double) -> Bool {
        return salary > 0
    }
}