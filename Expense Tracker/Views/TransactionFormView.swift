//
//  TransactionFormView.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/10/25.
//

import SwiftUI
import FirebaseAuth

struct TransactionFormView: View {
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var transactionService = TransactionService.shared
    @StateObject private var categoryService = CategoryService.shared
    
    @State private var amount: String = ""
    @State private var selectedType: String = "Expense"
    @State private var selectedCategoryId: String = ""
    @State private var note: String = ""
    @State private var selectedDate: Date = Date()
    @State private var errorMessage: String = ""
    
    var editingTransaction: TransactionModel?
    
    init(editingTransaction: TransactionModel? = nil) {
        self.editingTransaction = editingTransaction
    }
    
    var body: some View {
        Form {
            Section(header: Text("Transaction Details")) {
                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)
                
                Picker("Category", selection: $selectedCategoryId) {
                    Text("Select Category").tag("")
                    ForEach(categoryService.categories) { category in
                        Text(category.name).tag(category.id)
                    }
                }
                .onChange(of: selectedCategoryId) { newValue in
                    if !newValue.isEmpty, let category = categoryService.categories.first(where: { $0.id == newValue }) {
                        selectedType = category.type
                    }
                }
                
                Picker("Type", selection: $selectedType) {
                    Text("Income").tag("Income")
                    Text("Expense").tag("Expense")
                }
                
                DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                
                TextField("Note", text: $note)
            }
            
            if !errorMessage.isEmpty {
                Section {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
        }
        .navigationTitle(editingTransaction == nil ? "Add Transaction" : "Edit Transaction")
        .navigationBarItems(
            leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            },
            trailing: Button("Save") {
                saveTransaction()
            }
        )
        .onAppear {
            loadCategories()
            if let transaction = editingTransaction {
                amount = String(transaction.amount)
                selectedType = transaction.type
                selectedCategoryId = transaction.categoryid
                note = transaction.note
                selectedDate = transaction.date
            }
        }
    }
    
    private func loadCategories() {
        categoryService.loadCategories { _ in }
    }
    
    private func saveTransaction() {
        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = "Please enter a valid amount"
            return
        }
        
        guard !selectedCategoryId.isEmpty else {
            errorMessage = "Please select a category"
            return
        }
        
        guard let uid = AuthService.shared.currentUser?.id ?? Auth.auth().currentUser?.uid else {
            errorMessage = "User not authenticated"
            return
        }
        
        let transaction: TransactionModel
        
        if let editing = editingTransaction {
            var transaction = TransactionModel(
                id: editing.id,
                userid: uid,
                categoryid: selectedCategoryId,
                amount: amountValue,
                type: selectedType,
                date: selectedDate,
                note: note
            )
            
            transactionService.editTransaction(transaction: transaction) { result in
                handleSaveResult(result)
            }
        } else {
            let transaction = TransactionModel(
                id: nil,
                userid: uid,
                categoryid: selectedCategoryId,
                amount: amountValue,
                type: selectedType,
                date: selectedDate,
                note: note
            )
            
            transactionService.addTransaction(transaction: transaction) { result in
                handleSaveResult(result)
            }
        }
    }
    
    private func handleSaveResult(_ result: Result<Void, Error>) {
        switch result {
        case .success:
            presentationMode.wrappedValue.dismiss()
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}

struct TransactionFormView_Previews: PreviewProvider {
    static var previews: some View {
        TransactionFormView()
    }
}

