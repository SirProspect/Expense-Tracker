//
//  CategoryManagementView.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/10/25.
//

import SwiftUI
import FirebaseAuth

struct CategoryManagementView: View {
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var categoryService = CategoryService.shared
    
    @State private var showAddCategory = false
    @State private var editingCategory: CategoryModel?
    
    var body: some View {
        VStack {
            if categoryService.categories.isEmpty {
                Text("No categories yet")
                    .foregroundColor(.gray)
                    .padding()
            } else {
                List {
                    ForEach(categoryService.categories) { category in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(category.name)
                                    .font(.body)
                                Text(category.type)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                deleteCategory(categoryId: category.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            
                            Button {
                                editingCategory = category
                                showAddCategory = true
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        .navigationTitle("Manage Categories")
        .navigationBarItems(
            leading: Button("Close") {
                presentationMode.wrappedValue.dismiss()
            },
            trailing: Button(action: {
                editingCategory = nil
                showAddCategory = true
            }) {
                Image(systemName: "plus")
            }
        )
        .sheet(isPresented: $showAddCategory) {
            NavigationView {
                CategoryFormView(category: editingCategory)
            }
        }
        .onChange(of: showAddCategory) { isShowing in
            if !isShowing {
                editingCategory = nil
            }
        }
        .onAppear {
            loadCategories()
        }
    }
    
    private func loadCategories() {
        categoryService.loadCategories { _ in }
    }
    
    private func deleteCategory(categoryId: String) {
        categoryService.deleteCategory(categoryId: categoryId) { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                print("Error deleting category: \(error.localizedDescription)")
            }
        }
    }
}

struct CategoryFormView: View {
    
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var categoryService = CategoryService.shared
    
    var category: CategoryModel?
    
    @State private var name: String = ""
    @State private var selectedType: String = "Expense"
    @State private var errorMessage: String = ""
    
    var body: some View {
        Form {
            Section(header: Text("Category Details")) {
                TextField("Category Name", text: $name)
                
                Picker("Type", selection: $selectedType) {
                    Text("Income").tag("Income")
                    Text("Expense").tag("Expense")
                }
            }
            
            if !errorMessage.isEmpty {
                Section {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
        }
        .navigationTitle(category == nil ? "Add Category" : "Edit Category")
        .navigationBarItems(
            leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            },
            trailing: Button("Save") {
                saveCategory()
            }
        )
        .onAppear {
            if let category = category {
                name = category.name
                selectedType = category.type
            } else {
                name = ""
                selectedType = "Expense"
            }
        }
    }
    
    private func saveCategory() {
        guard !name.isEmpty else {
            errorMessage = "Please enter a category name"
            return
        }
        
        guard let uid = AuthService.shared.currentUser?.id ?? Auth.auth().currentUser?.uid else {
            errorMessage = "User not authenticated"
            return
        }
        
        let categoryModel: CategoryModel
        
        if let editing = category {
            categoryModel = CategoryModel(
                id: editing.id,
                userid: uid,
                name: name,
                type: selectedType
            )
            
            categoryService.editCategory(category: categoryModel) { result in
                handleSaveResult(result)
            }
        } else {
            categoryModel = CategoryModel(
                id: "",
                userid: uid,
                name: name,
                type: selectedType
            )
            
            categoryService.addCategory(category: categoryModel) { result in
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

struct CategoryManagementView_Previews: PreviewProvider {
    static var previews: some View {
        CategoryManagementView()
    }
}


