//
//  MainTabView.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/12/25.
//

import SwiftUI
import UIKit

struct MainTabView: View {
    @StateObject private var transactionService = TransactionService.shared
    @StateObject private var categoryService = CategoryService.shared
    @StateObject private var authService = AuthService.shared
    
    @State private var selectedTab = 0
    @State private var showTransactionForm = false
    @State private var showCategoryManagement = false
    @State private var editingTransaction: TransactionModel?
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardTabView(
                showTransactionForm: $showTransactionForm,
                showCategoryManagement: $showCategoryManagement,
                editingTransaction: $editingTransaction
            )
            .tabItem {
                Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
            }
            .tag(0)
            
            TransactionsTabView(
                showTransactionForm: $showTransactionForm,
                editingTransaction: $editingTransaction
            )
            .tabItem {
                Label("Transactions", systemImage: selectedTab == 1 ? "list.bullet.rectangle.fill" : "list.bullet.rectangle")
            }
            .tag(1)
            
            CategoriesTabView(
                showCategoryManagement: $showCategoryManagement
            )
            .tabItem {
                Label("Categories", systemImage: selectedTab == 2 ? "folder.fill" : "folder")
            }
            .tag(2)
            
            AnalyticsTabView()
            .tabItem {
                Label("Analytics", systemImage: selectedTab == 3 ? "chart.bar.fill" : "chart.bar")
            }
            .tag(3)
        }
        .accentColor(.blue)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.systemGray6
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        .sheet(isPresented: $showTransactionForm) {
            NavigationView {
                TransactionFormView(editingTransaction: editingTransaction)
            }
        }
        .onChange(of: showTransactionForm) { isShowing in
            if !isShowing {
                editingTransaction = nil
            }
        }
        .sheet(isPresented: $showCategoryManagement) {
            NavigationView {
                CategoryManagementView()
            }
        }
    }
}

struct DashboardTabView: View {
    @StateObject private var transactionService = TransactionService.shared
    @StateObject private var categoryService = CategoryService.shared
    @StateObject private var authService = AuthService.shared
    
    @Binding var showTransactionForm: Bool
    @Binding var showCategoryManagement: Bool
    @Binding var editingTransaction: TransactionModel?
    @State private var showAnalytics = false
    @State private var showEditName = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        HStack(spacing: 8) {
                            Text(authService.currentUser?.displayName ?? "User")
                                .font(.title)
                                .fontWeight(.bold)
                            Button(action: {
                                showEditName = true
                            }) {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    Spacer()
                    Button(action: {
                        authService.signOut()
                    }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.title3)
                            .foregroundColor(.red)
                            .padding(8)
                            .background(Color.red.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                HStack(spacing: 12) {
                    SummaryCard(title: "Today", amount: calculateDailyTotal(), color: .blue)
                    SummaryCard(title: "This Week", amount: calculateWeeklyTotal(), color: .green)
                    SummaryCard(title: "This Month", amount: calculateMonthlyTotal(), color: .orange)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                HStack(spacing: 12) {
                    ActionButton(
                        icon: "plus.circle.fill",
                        title: "Add",
                        subtitle: "Transaction",
                        color: .blue,
                        action: { showTransactionForm = true }
                    )
                    
                    ActionButton(
                        icon: "folder.fill",
                        title: "Manage",
                        subtitle: "Categories",
                        color: .green,
                        action: { showCategoryManagement = true }
                    )
                    
                    ActionButton(
                        icon: "chart.bar.fill",
                        title: "View",
                        subtitle: "Analytics",
                        color: .orange,
                        action: { showAnalytics = true }
                    )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Recent Transactions")
                            .font(.headline)
                            .fontWeight(.semibold)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    
                    if transactionService.transactions.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "tray")
                                .font(.system(size: 50))
                                .foregroundColor(.gray.opacity(0.5))
                            Text("No transactions yet")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(transactionService.transactions.prefix(5))) { transaction in
                                TransactionCardView(transaction: transaction)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 8)
                                    .onTapGesture {
                                        editingTransaction = transaction
                                        showTransactionForm = true
                                    }
                                
                                if transaction.id != transactionService.transactions.prefix(5).last?.id {
                                    Divider()
                                        .padding(.leading, 20)
                                }
                            }
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 20)
                
                Color.clear
                    .frame(height: 100)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadData()
        }
        .sheet(isPresented: $showAnalytics) {
            AnalyticsView()
        }
        .sheet(isPresented: $showEditName) {
            EditNameView()
        }
    }
    
    private func loadData() {
        transactionService.loadTransactions { _ in }
        categoryService.loadCategories { _ in }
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
}

struct TransactionsTabView: View {
    @StateObject private var transactionService = TransactionService.shared
    @Binding var showTransactionForm: Bool
    @Binding var editingTransaction: TransactionModel?
    
    @State private var selectedType: String = "All"
    @State private var selectedPeriod: String = "All"
    
    var filteredTransactions: [TransactionModel] {
        var filtered = transactionService.transactions
        
        if selectedType != "All" {
            filtered = filtered.filter { $0.type == selectedType }
        }
        
        if selectedPeriod != "All" {
            let now = Date()
            let calendar = Calendar.current
            
            switch selectedPeriod {
            case "Week":
                let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
                filtered = filtered.filter { $0.date >= weekAgo }
            case "Month":
                let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
                filtered = filtered.filter { $0.date >= monthAgo }
            case "Year":
                let yearAgo = calendar.date(byAdding: .year, value: -1, to: now) ?? now
                filtered = filtered.filter { $0.date >= yearAgo }
            default:
                break
            }
        }
        
        return filtered.sorted { $0.date > $1.date }
    }
    
    var filteredTotal: Double {
        filteredTransactions.reduce(0) { total, transaction in
            transaction.type == "Income" ? total + transaction.amount : total - transaction.amount
        }
    }
    
    var incomeTotal: Double {
        filteredTransactions.filter { $0.type == "Income" }.reduce(0) { $0 + $1.amount }
    }
    
    var expenseTotal: Double {
        filteredTransactions.filter { $0.type == "Expense" }.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Transactions")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                Spacer()
                Button(action: {
                    editingTransaction = nil
                    showTransactionForm = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)
            
            VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "line.3.horizontal.decrease")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("Filter by Type")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Spacer()
                        }
                        .padding(.horizontal, 4)
                        
                        Picker("Type", selection: $selectedType) {
                            Text("All").tag("All")
                            Text("Income").tag("Income")
                            Text("Expense").tag("Expense")
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    )
                    
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "calendar")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("Filter by Period")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Spacer()
                        }
                        .padding(.horizontal, 4)
                        
                        Picker("Period", selection: $selectedPeriod) {
                            Text("All").tag("All")
                            Text("Week").tag("Week")
                            Text("Month").tag("Month")
                            Text("Year").tag("Year")
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                    )
                    
                    if !filteredTransactions.isEmpty {
                        VStack(spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "list.bullet.rectangle")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                        Text("\(filteredTransactions.count) transaction\(filteredTransactions.count == 1 ? "" : "s")")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }
                                    Text("$\(String(format: "%.2f", filteredTotal))")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(filteredTotal >= 0 ? .green : .red)
                                }
                                Spacer()
                            }
                            
                            Divider()
                            
                            HStack(spacing: 20) {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(Color.green.opacity(0.2))
                                        .frame(width: 8, height: 8)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Income")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Text("$\(String(format: "%.2f", incomeTotal))")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.green)
                                    }
                                }
                                
                                Spacer()
                                
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(Color.red.opacity(0.2))
                                        .frame(width: 8, height: 8)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Expense")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Text("$\(String(format: "%.2f", expenseTotal))")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            filteredTotal >= 0 ? Color.green.opacity(0.1) : Color.red.opacity(0.1),
                                            Color(.systemGroupedBackground)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                        )
                    }
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                
                if filteredTransactions.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        Text(transactionService.transactions.isEmpty ? "No transactions yet" : "No transactions match your filters")
                            .font(.title3)
                            .foregroundColor(.gray)
                        if transactionService.transactions.isEmpty {
                            Button(action: {
                                showTransactionForm = true
                            }) {
                                Text("Add Your First Transaction")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: 200)
                                    .background(Color.blue)
                                    .cornerRadius(10)
                            }
                            .padding(.top, 8)
                        } else {
                            Button(action: {
                                selectedType = "All"
                                selectedPeriod = "All"
                            }) {
                                Text("Clear Filters")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                    .padding()
                                    .frame(maxWidth: 200)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(10)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredTransactions) { transaction in
                            TransactionCardView(transaction: transaction)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        if let id = transaction.id {
                                            deleteTransaction(transactionId: id)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    
                                    Button {
                                        editingTransaction = transaction
                                        showTransactionForm = true
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(.blue)
                                }
                                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                                .listRowSeparator(.hidden)
                                .onTapGesture {
                                    editingTransaction = transaction
                                    showTransactionForm = true
                                }
                        }
                        
                    }
                    .listStyle(PlainListStyle())
                    .contentMargins(.bottom, 100, for: .scrollContent)
                }
            }
            .onAppear {
                transactionService.loadTransactions { _ in }
            }
    }
    
    private func deleteTransaction(transactionId: String) {
        transactionService.deleteTransaction(transactionId: transactionId) { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                print("Error deleting transaction: \(error.localizedDescription)")
            }
        }
    }
}

struct CategoriesTabView: View {
    @StateObject private var categoryService = CategoryService.shared
    @StateObject private var transactionService = TransactionService.shared
    @Binding var showCategoryManagement: Bool
    
    func getCategoryTotal(categoryId: String) -> Double {
        transactionService.transactions
            .filter { $0.categoryid == categoryId }
            .reduce(0) { total, transaction in
                transaction.type == "Income" ? total + transaction.amount : total - transaction.amount
            }
    }
    
    var body: some View {
        VStack {
            HStack {
                Text("Categories")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                Spacer()
                Button(action: {
                    showCategoryManagement = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.green)
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)
            
            if categoryService.categories.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "folder")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No categories yet")
                            .font(.title3)
                            .foregroundColor(.gray)
                        Button(action: {
                            showCategoryManagement = true
                        }) {
                            Text("Add Your First Category")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: 200)
                                .background(Color.green)
                                .cornerRadius(10)
                        }
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(categoryService.categories) { category in
                                CategoryCardView(category: category, total: getCategoryTotal(categoryId: category.id))
                                    .padding(.horizontal, 20)
                            }
                            
                            Color.clear
                                .frame(height: 100)
                        }
                        .padding(.vertical, 10)
                    }
                }
            }
            .onAppear {
                categoryService.loadCategories { _ in }
                transactionService.loadTransactions { _ in }
            }
    }
}

struct AnalyticsTabView: View {
    var body: some View {
        AnalyticsView()
    }
}

struct ActionButton: View {
    var icon: String
    var title: String
    var subtitle: String
    var color: Color
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(color)
                VStack(spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct TransactionCardView: View {
    var transaction: TransactionModel
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(transaction.type == "Income" ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: transaction.type == "Income" ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                        .foregroundColor(transaction.type == "Income" ? .green : .red)
                        .font(.title3)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.note.isEmpty ? "Transaction" : transaction.note)
                    .font(.body)
                    .fontWeight(.medium)
                Text(transaction.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("\(transaction.type == "Income" ? "+" : "-")$\(String(format: "%.2f", transaction.amount))")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(transaction.type == "Income" ? .green : .red)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct CategoryCardView: View {
    var category: CategoryModel
    var total: Double = 0.0
    
    var body: some View {
        HStack {
            Circle()
                .fill(category.type == "Income" ? Color.green.opacity(0.2) : Color.blue.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: category.type == "Income" ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                        .foregroundColor(category.type == "Income" ? .green : .blue)
                        .font(.title3)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.name)
                    .font(.body)
                    .fontWeight(.semibold)
                HStack(spacing: 8) {
                    Text(category.type)
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("$\(String(format: "%.2f", total))")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(total >= 0 ? .green : .red)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct SummaryCard: View {
    var title: String
    var amount: Double
    var color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text("$\(String(format: "%.2f", amount))")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [color.opacity(0.15), color.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

struct EditNameView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var authService = AuthService.shared
    
    @State private var displayName: String = ""
    @State private var errorMessage: String = ""
    @State private var isLoading: Bool = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Change Name")) {
                    TextField("Name", text: $displayName)
                }
                
                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Edit Name")
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("Save") {
                    saveName()
                }
                .disabled(isLoading || displayName.isEmpty)
            )
            .onAppear {
                displayName = authService.currentUser?.displayName ?? ""
            }
        }
    }
    
    private func saveName() {
        guard !displayName.isEmpty else {
            errorMessage = "Please enter a name"
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        authService.updateProfile(displayName: displayName) { result in
            isLoading = false
            switch result {
            case .success:
                presentationMode.wrappedValue.dismiss()
            case .failure(let error):
                errorMessage = "Failed to update name. Please try again"
            }
        }
    }
}

