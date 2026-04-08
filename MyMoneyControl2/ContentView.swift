//
//  ContentView.swift
//  Money
//
//  Redesigned for iPhone 17 / iOS 26
//

import SwiftUI

// MARK: - Color Helpers (prefixed to avoid SDK conflicts)

private let mBlue      = Color(red: 0.18, green: 0.55, blue: 1.00)
private let mBlueSoft  = Color(red: 0.18, green: 0.55, blue: 1.00).opacity(0.13)
private let mRed       = Color(red: 1.00, green: 0.23, blue: 0.23)
private let mRedSoft   = Color(red: 1.00, green: 0.23, blue: 0.23).opacity(0.13)
private let mGreen     = Color(red: 0.13, green: 0.77, blue: 0.46)
private let mGreenSoft = Color(red: 0.13, green: 0.77, blue: 0.46).opacity(0.13)

// MARK: - BudgetResult

struct BudgetResult: Equatable {
    let totalExpenses:     Double
    let remainingBalance:  Double
    let expensePercentage: Double
    let savingPercentage:  Double
    let recommendation:    String

    static func == (lhs: BudgetResult, rhs: BudgetResult) -> Bool {
        lhs.totalExpenses == rhs.totalExpenses &&
        lhs.remainingBalance == rhs.remainingBalance
    }
}

// MARK: - ContentView

struct ContentView: View {

    @State private var salary        = ""
    @State private var food          = ""
    @State private var transport     = ""
    @State private var studies       = ""
    @State private var entertainment = ""
    @State private var services      = ""
    @State private var others        = ""
    @State private var savingGoal    = ""

    @State private var result:       BudgetResult? = nil
    @State private var showingError  = false
    @State private var showResults   = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {

                ScrollView {
                    VStack(spacing: 20) {
                        headerView
                        incomeCard
                        expensesCard
                        goalCard
                        Color.clear.frame(height: 96)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(Color(.systemGroupedBackground))

                ctaButton
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("My Money")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                }
            }
            .sheet(isPresented: $showResults) {
                if let r = result {
                    ResultsSheet(result: r)
                        //.presentationDetents([.medium, .large])
                        //.presentationDragIndicator(.visible)
                        //.presentationCornerRadius(32)
                }
            }
            .alert("Entrada inválida", isPresented: $showingError) {
                Button("Entendido", role: .cancel) {}
            } message: {
                Text("Verifica que todos los campos tengan números válidos y que el salario sea mayor a 0.")
            }
        }
    }

    // MARK: - Subviews

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Control de presupuesto")
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text("Ingresa tus ingresos y gastos del mes")
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var incomeCard: some View {
        MCard(icon: "arrow.down.circle.fill", iconColor: mGreen, title: "Ingresos") {
            MField(label: "Salario mensual", value: $salary)
        }
    }

    private var expensesCard: some View {
        MCard(icon: "arrow.up.circle.fill", iconColor: mRed, title: "Gastos") {
            VStack(spacing: 0) {
                MField(label: "Alimentación",    value: $food,          divider: true)
                MField(label: "Transporte",      value: $transport,     divider: true)
                MField(label: "Estudios",        value: $studies,       divider: true)
                MField(label: "Entretenimiento", value: $entertainment, divider: true)
                MField(label: "Servicios",       value: $services,      divider: true)
                MField(label: "Otros",           value: $others,        divider: false)
            }
        }
    }

    private var goalCard: some View {
        MCard(icon: "star.circle.fill", iconColor: mBlue, title: "Meta de ahorro") {
            MField(label: "Monto objetivo", value: $savingGoal)
        }
    }

    private var ctaButton: some View {
        Button(action: calculate) {
            HStack(spacing: 10) {
                Image(systemName: "chart.pie.fill")
                Text("Calcular presupuesto")
            }
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [mBlue, Color(red: 0.10, green: 0.38, blue: 0.95)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: mBlue.opacity(0.4), radius: 14, x: 0, y: 7)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 28)
        .background(.ultraThinMaterial)
    }

    // MARK: - Logic

    private func parse(_ raw: String) -> Double? {
        let text = raw.trimmingCharacters(in: .whitespaces)
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale.current
        if let n = f.number(from: text) { return n.doubleValue }
        return Double(text)
    }

    private func calculate() {
        guard
            let sal  = parse(salary),        Validator.isValidAmount(sal),  Validator.isSalaryGreaterThanZero(sal),
            let fd   = parse(food),           Validator.isValidAmount(fd),
            let tr   = parse(transport),      Validator.isValidAmount(tr),
            let st   = parse(studies),        Validator.isValidAmount(st),
            let en   = parse(entertainment),  Validator.isValidAmount(en),
            let sv   = parse(services),       Validator.isValidAmount(sv),
            let ot   = parse(others),         Validator.isValidAmount(ot),
            let goal = parse(savingGoal),     Validator.isValidAmount(goal)
        else {
            showingError = true
            return
        }

        let data = BudgetData(
            salary: sal, food: fd, transport: tr,
            studies: st, entertainment: en,
            services: sv, others: ot, savingGoal: goal
        )

        let calc = BudgetCalculator()
        let rec  = RecommendationEngine()

        let expenses = calc.totalExpenses(data: data)
        let balance  = calc.remainingBalance(data: data)
        let expPct   = calc.expensePercentage(data: data)
        let savPct   = calc.savingPercentage(data: data)
        let advice   = rec.getRecommendation(
            data: data,
            remainingBalance: balance,
            expensePercentage: expPct
        )

        result      = BudgetResult(
            totalExpenses:     expenses,
            remainingBalance:  balance,
            expensePercentage: expPct,
            savingPercentage:  savPct,
            recommendation:    advice
        )
        showResults = true
    }
}

// MARK: - MCard

struct MCard<Content: View>: View {
    let icon:      String
    let iconColor: Color
    let title:     String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(iconColor)
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)

            Divider().padding(.horizontal, 16)

            content().padding(.bottom, 4)
        }
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

// MARK: - MField
// FocusState is intentionally NOT passed as a parameter — doing so crashes on iOS 26.

struct MField: View {
    let label:   String
    @Binding var value: String
    var divider: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(label)
                    .font(.system(size: 15))
                    .foregroundStyle(.primary)
                Spacer()
                HStack(spacing: 3) {
                    Text("$")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.secondary)
                    TextField("0.00", text: $value)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(.system(size: 15, weight: .semibold).monospacedDigit())
                        .frame(maxWidth: 120)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)

            if divider {
                Divider().padding(.leading, 16)
            }
        }
    }
}

// MARK: - ResultsSheet

struct ResultsSheet: View {
    let result: BudgetResult
    @Environment(\.dismiss) private var dismiss

    private var healthy:      Bool  { result.remainingBalance >= 0 }
    private var balanceColor: Color { healthy ? mGreen : mRed }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroCard
                    breakdownCard
                    chartCard
                    recommendationCard
                    Color.clear.frame(height: 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Resumen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { dismiss() }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(mBlue)
                }
            }
        }
    }

    private var heroCard: some View {
        VStack(spacing: 8) {
            Text("Saldo disponible")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(1)

            Text(result.remainingBalance, format: .currency(code: "USD"))
                .font(.system(size: 46, weight: .bold, design: .rounded))
                .foregroundStyle(balanceColor)
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Label(
                healthy ? "Presupuesto bajo control" : "Gastos superan los ingresos",
                systemImage: healthy ? "checkmark.seal.fill" : "exclamationmark.triangle.fill"
            )
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(balanceColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(healthy ? mGreenSoft : mRedSoft)
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var breakdownCard: some View {
        MCard(icon: "list.bullet.clipboard.fill", iconColor: mBlue, title: "Desglose") {
            VStack(spacing: 0) {
                RRow(label: "Total gastos",
                     value: result.totalExpenses.formatted(.currency(code: "USD")),
                     color: mRed, divider: true)
                RRow(label: "Saldo restante",
                     value: result.remainingBalance.formatted(.currency(code: "USD")),
                     color: balanceColor, divider: true)
                RRow(label: "% en gastos",
                     value: String(format: "%.1f%%", result.expensePercentage),
                     color: result.expensePercentage > 80 ? mRed : .primary, divider: true)
                RRow(label: "% de ahorro",
                     value: String(format: "%.1f%%", result.savingPercentage),
                     color: result.savingPercentage >= 20 ? mGreen : .secondary, divider: false)
            }
        }
    }

    private var chartCard: some View {
        MCard(icon: "chart.pie.fill", iconColor: mBlue, title: "Distribución") {
            VStack(spacing: 14) {
                DonutView(
                    expPct: min(result.expensePercentage / 100, 1),
                    savPct: min(max(result.savingPercentage / 100, 0), 1)
                )
                .frame(height: 160)
                .padding(.top, 12)

                HStack(spacing: 24) {
                    legendDot(mRed,   "Gastos \(String(format: "%.0f", result.expensePercentage))%")
                    legendDot(mGreen, "Ahorro \(String(format: "%.0f", max(result.savingPercentage, 0)))%")
                }
                .font(.system(size: 13, weight: .medium))
                .padding(.bottom, 14)
            }
        }
    }

    private func legendDot(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(label).foregroundStyle(.secondary)
        }
    }

    private var recommendationCard: some View {
        MCard(icon: "lightbulb.fill", iconColor: .yellow, title: "Recomendación") {
            Text(result.recommendation)
                .font(.system(size: 15))
                .foregroundStyle(balanceColor)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
        }
    }
}

// MARK: - RRow

struct RRow: View {
    let label:   String
    let value:   String
    let color:   Color
    var divider: Bool = true

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(label)
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(value)
                    .font(.system(size: 15, weight: .semibold).monospacedDigit())
                    .foregroundStyle(color)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            if divider { Divider().padding(.leading, 16) }
        }
    }
}

// MARK: - DonutView

struct DonutView: View {
    let expPct: Double
    let savPct: Double

    @State private var drawn = false
    private let lw: CGFloat = 20

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(.systemFill), lineWidth: lw)

            Circle()
                .trim(from: 0, to: drawn ? expPct : 0)
                .stroke(mRed, style: StrokeStyle(lineWidth: lw, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.75).delay(0.05), value: drawn)

            Circle()
                .trim(from: expPct, to: drawn ? min(expPct + savPct, 1) : expPct)
                .stroke(mGreen, style: StrokeStyle(lineWidth: lw, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.75).delay(0.25), value: drawn)

            VStack(spacing: 1) {
                Text("\(Int(expPct * 100))%")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text("gastos")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(lw / 2)
        .onAppear { drawn = true }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
