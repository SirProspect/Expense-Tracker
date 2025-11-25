//
//  TransactionService.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/5/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class TransactionService: ObservableObject {

    static let shared = TransactionService()
    @Published var transactions: [TransactionModel] = []

    private let db = Firestore.firestore()

    private func col(uid: String) -> CollectionReference {
        db.collection("users").document(uid).collection("transactions")
    }

    func loadTransactions(completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.success(())) }
            col(uid: uid).order(by: "date", descending: true).getDocuments { snap, err in
                if let err = err { return completion(.failure(err)) }
                var list: [TransactionModel] = []
                for d in snap?.documents ?? [] {
                    let data = d.data()
                let item = TransactionModel(
                    id: d.documentID,
                    userid: data["userid"] as? String ?? uid,
                    categoryid: data["categoryid"] as? String ?? "other",
                    amount: data["amount"] as? Double ?? 0,
                    type: data["type"] as? String ?? "Expense",
                    date: (data["date"] as? Timestamp)?.dateValue() ?? Date(),
                    note: data["note"] as? String ?? ""
                )
                    list.append(item)
                }
                DispatchQueue.main.async { self.transactions = list }
                completion(.success(()))
            }
        } catch {
            completion(.failure(error))
        }
    }

    func addTransaction(transaction: TransactionModel, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.failure(SimpleError(message: "Not logged in"))) }
            let data: [String: Any] = [
                "userid": uid,
                "categoryid": transaction.categoryid,
                "amount": transaction.amount,
                "type": transaction.type,
                "date": Timestamp(date: transaction.date),
                "note": transaction.note
            ]
            let docRef = col(uid: uid).document()
            docRef.setData(data) { e in
                if let e = e {
                    completion(.failure(e))
                } else {
                    var newTransaction = transaction
                    newTransaction.id = docRef.documentID
                    DispatchQueue.main.async {
                        self.transactions.insert(newTransaction, at: 0)
                        self.transactions.sort { $0.date > $1.date }
                    }
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func editTransaction(transaction: TransactionModel, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid,
                  let id = transaction.id else { return completion(.failure(SimpleError(message: "No id"))) }

            let data: [String: Any] = [
                "categoryid": transaction.categoryid,
                "amount": transaction.amount,
                "type": transaction.type,
                "date": Timestamp(date: transaction.date),
                "note": transaction.note
            ]
            col(uid: uid).document(id).setData(data, merge: true) { e in
                if let e = e {
                    completion(.failure(e))
                } else {
                    DispatchQueue.main.async {
                        if let index = self.transactions.firstIndex(where: { $0.id == id }) {
                            self.transactions[index] = transaction
                            self.transactions.sort { $0.date > $1.date }
                        }
                    }
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func deleteTransaction(transactionId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        do {
            guard let uid = Auth.auth().currentUser?.uid else { return completion(.failure(SimpleError(message: "Not logged in"))) }
            col(uid: uid).document(transactionId).delete { e in
                if let e = e {
                    completion(.failure(e))
                } else {
                    DispatchQueue.main.async {
                        self.transactions.removeAll { $0.id == transactionId }
                    }
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
}


