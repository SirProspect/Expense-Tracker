//
//  CategoryService.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/6/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class CategoryService: ObservableObject {

    static let shared = CategoryService()
    @Published var categories: [CategoryModel] = []

    private let db = Firestore.firestore()

    private func col(uid: String) -> CollectionReference {
        db.collection("users").document(uid).collection("categories")
    }

    func loadCategories(completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.success(())) }
            col(uid: uid).getDocuments { snap, err in
                if let err = err { return completion(.failure(err)) }
                var list: [CategoryModel] = []
                for d in snap?.documents ?? [] {
                    let x = d.data()
                    let c = CategoryModel(
                        id: d.documentID,
                        userid: x["userid"] as? String ?? uid,
                        name: x["name"] as? String ?? "Unknown",
                        type: x["type"] as? String ?? "Expense"
                    )
                    list.append(c)
                }
                DispatchQueue.main.async { self.categories = list }
                completion(.success(()))
            }
        } catch {
            completion(.failure(error))
        }
    }

    func addCategory(category: CategoryModel, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.failure(SimpleError(message: "Not logged in"))) }
            let doc = col(uid: uid).document()
            let data: [String: Any] = [
                "userid": uid,
                "name": category.name,
                "type": category.type
            ]
            doc.setData(data) { e in
                if let e = e { completion(.failure(e)) }
                else { self.loadCategories(completion: completion) }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func editCategory(category: CategoryModel, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.failure(SimpleError(message: "Not logged in"))) }
            col(uid: uid).document(category.id).setData([
                "userid": uid,
                "name": category.name,
                "type": category.type
            ], merge: true) { e in
                if let e = e { completion(.failure(e)) }
                else { self.loadCategories(completion: completion) }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func deleteCategory(categoryId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.failure(SimpleError(message: "Not logged in"))) }
            col(uid: uid).document(categoryId).delete { e in
                if let e = e { completion(.failure(e)) }
                else { self.loadCategories(completion: completion) }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    func createDefaultCategories(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            return completion(.failure(SimpleError(message: "Not logged in")))
        }
        
        let defaults: [(name: String, type: String)] = [
            ("Salary", "Income"),
            ("Freelance", "Income"),
            ("Investments", "Income"),
            ("Side Hustle", "Income"),
            ("Subscriptions", "Expense"),
            ("Utilities", "Expense"),
            ("Rent", "Expense"),
            ("Groceries", "Expense"),
            ("Transportation", "Expense"),
            ("Entertainment", "Expense"),
            ("Food & Dining", "Expense"),
            ("Shopping", "Expense"),
            ("Healthcare", "Expense")
        ]
        
        let batch = db.batch()
        
        for item in defaults {
            let doc = col(uid: uid).document()
            let data: [String: Any] = [
                "userid": uid,
                "name": item.name,
                "type": item.type
            ]
            batch.setData(data, forDocument: doc)
        }
        
        batch.commit { error in
            if let error = error {
                completion(.failure(error))
            } else {
                self.loadCategories(completion: completion)
            }
        }
    }
}




