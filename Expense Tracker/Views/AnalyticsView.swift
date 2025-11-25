//
//  AnalyticsView.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/11/25.
//

import SwiftUI

struct AnalyticsView: View {
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var transactionService = TransactionService.shared
    @StateObject private var categoryService = CategoryService.shared
    
    var body: some View {
        ScrollView {
                VStack(spacing: 20) {
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Summary")
                            .font(.title2)
                            .bold()
                            .padding(.horizontal)
                        
                        SummaryRow(title: "Daily Total", amount: calculateDailyTotal())
                        SummaryRow(title: "Weekly Total", amount: calculateWeeklyTotal())
                        SummaryRow(title: "Monthly Total", amount: calculateMonthlyTotal())
                    }
                    .padding(.vertical)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Income vs Expense")
                            .font(.title2)
                            .bold()
                            .padding(.horizontal)
                        
                        let income = calculateIncome()
                        let expense = calculateExpense()
                        let total = income + expense
                        
                        if total > 0 {
                            VStack(spacing: 10) {
                                ProgressBar(title: "Income", amount: income, total: total, color: .green)
                                ProgressBar(title: "Expense", amount: expense, total: total, color: .red)
                            }
                            .padding(.horizontal)
                        } else {
                            Text("No data available")
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Category Breakdown")
                            .font(.title2)
                            .bold()
                            .padding(.horizontal)
                        
                        if transactionService.transactions.isEmpty {
                            Text("No transactions yet")
                                .foregroundColor(.gray)
                                .padding(.horizontal)
                        } else {
                            VStack(alignment: .leading, spacing: 20) {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "arrow.down.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.headline)
                                        Text("Income Categories")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal)
                                    
                                    let incomeCategories = getIncomeCategoryBreakdown()
                                    if incomeCategories.isEmpty {
                                        Text("No income transactions")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                            .padding(.horizontal)
                                    } else {
                                        ForEach(Array(incomeCategories.enumerated()), id: \.offset) { index, item in
                                            CategoryRow(categoryName: item.0, amount: item.1, isIncome: true)
                                        }
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "arrow.up.circle.fill")
                                            .foregroundColor(.red)
                                            .font(.headline)
                                        Text("Expense Categories")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal)
                                    
                                    let expenseCategories = getExpenseCategoryBreakdown()
                                    if expenseCategories.isEmpty {
                                        Text("No expense transactions")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                            .padding(.horizontal)
                                    } else {
                                        ForEach(Array(expenseCategories.enumerated()), id: \.offset) { index, item in
                                            CategoryRow(categoryName: item.0, amount: item.1, isIncome: false)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical)
                }
                
                Color.clear
                    .frame(height: 100)
            }
            .navigationTitle("Analytics")
            .navigationBarItems(
                trailing: Button("Close") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .onAppear {
                transactionService.loadTransactions { _ in }
                categoryService.loadCategories { _ in }
            }
    }
    
    private func calculateDailyTotal() -> Double {
        let today = Calendar.current.startOfDay(for: Date())
        return transactionService.transactions
            .filter { Calendar.current.startOfDay(for: $0.date) == today }
            .reduce(0) { total, transaction in
                transaction.type == "Income" ? total + transaction.amount : total - transaction.amount
            }
    }
    
    private func calculateWeeklyTotal() -> Double {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return transactionService.transactions
            .filter { $0.date >= weekAgo }
            .reduce(0) { total, transaction in
                transaction.type == "Income" ? total + transaction.amount : total - transaction.amount
            }
    }
    
    private func calculateMonthlyTotal() -> Double {
        let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        return transactionService.transactions
            .filter { $0.date >= monthAgo }
            .reduce(0) { total, transaction in
                transaction.type == "Income" ? total + transaction.amount : total - transaction.amount
            }
    }
    
    private func calculateIncome() -> Double {
        return transactionService.transactions
            .filter { $0.type == "Income" }
            .reduce(0) { $0 + $1.amount }
    }
    
    private func calculateExpense() -> Double {
        return transactionService.transactions
            .filter { $0.type == "Expense" }
            .reduce(0) { $0 + $1.amount }
    }
    
    private func getIncomeCategoryBreakdown() -> [(String, Double)] {
        var categoryTotals: [String: Double] = [:]
        
        for transaction in transactionService.transactions where transaction.type == "Income" {
            categoryTotals[transaction.categoryid, default: 0] += transaction.amount
        }
        
        return categoryTotals.sorted { $0.value > $1.value }
            .map { categoryId, amount in
                let categoryName = categoryService.categories.first(where: { $0.id == categoryId })?.name ?? "Unknown"
                return (categoryName, amount)
            }
    }
    
    private func getExpenseCategoryBreakdown() -> [(String, Double)] {
        var categoryTotals: [String: Double] = [:]
        
        for transaction in transactionService.transactions where transaction.type == "Expense" {
            categoryTotals[transaction.categoryid, default: 0] += transaction.amount
        }
        
        return categoryTotals.sorted { $0.value > $1.value }
            .map { categoryId, amount in
                let categoryName = categoryService.categories.first(where: { $0.id == categoryId })?.name ?? "Unknown"
                return (categoryName, amount)
            }
    }
}

struct SummaryRow: View {
    var title: String
    var amount: Double
    
    var body: some View {
        HStack {
            Text(title)
                .font(.body)
            Spacer()
            Text("$\(String(format: "%.2f", amount))")
                .font(.body)
                .bold()
                .foregroundColor(amount >= 0 ? .green : .red)
        }
        .padding(.horizontal)
    }
}

struct ProgressBar: View {
    var title: String
    var amount: Double
    var total: Double
    var color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.body)
                Spacer()
                Text("$\(String(format: "%.2f", amount))")
                    .font(.body)
                    .bold()
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 20)
                        .cornerRadius(10)
                    
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * CGFloat(amount / total), height: 20)
                        .cornerRadius(10)
                }
            }
            .frame(height: 20)
        }
    }
}

struct CategoryRow: View {
    var categoryName: String
    var amount: Double
    var isIncome: Bool = true
    
    var body: some View {
        HStack {
            Text(categoryName)
                .font(.body)
            Spacer()
            Text("$\(String(format: "%.2f", amount))")
                .font(.body)
                .bold()
                .foregroundColor(isIncome ? .green : .red)
        }
        .padding(.horizontal)
    }
}

struct AnalyticsView_Previews: PreviewProvider {
    static var previews: some View {
        AnalyticsView()
    }
}

