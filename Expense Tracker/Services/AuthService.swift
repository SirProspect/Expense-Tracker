//
//  AuthService.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/3/25.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

struct SimpleError: Error {
    let message: String
    var localizedDescription: String { message }
}

class AuthService: ObservableObject {

    static let shared = AuthService()

    @Published var currentUser: AppUser?

    private let db = Firestore.firestore()

    func signUp(email: String, password: String, displayName: String,
                completion: @escaping (Result<AppUser, Error>) -> Void) {
        do {
            Auth.auth().createUser(withEmail: email, password: password) { result, error in
                if let error = error {
                    return completion(.failure(error))
                }
                guard let user = result?.user else {
                    return completion(.failure(SimpleError(message: "No user found")))
                }

                let appUser = AppUser(id: user.uid, email: email, displayName: displayName, isActive: true)
                let data: [String: Any] = [
                    "id": appUser.id ?? user.uid,
                    "email": appUser.email,
                    "displayName": appUser.displayName,
                    "isActive": appUser.isActive
                ]
                self.db.collection("users").document(user.uid).setData(data) { e in
                    if let e = e {
                        return completion(.failure(e))
                    }
                    DispatchQueue.main.async { self.currentUser = appUser }
                    
                    CategoryService.shared.createDefaultCategories { _ in }
                    
                    completion(.success(appUser))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }

    func login(email: String, password: String, completion: @escaping (Result<AppUser?, Error>) -> Void) {
        do {
            Auth.auth().signIn(withEmail: email, password: password) { _, error in
                if let error = error { return completion(.failure(error)) }
                self.fetchCurrentAppUser(completion: completion)
            }
        } catch {
            completion(.failure(error))
        }
    }

    func fetchCurrentAppUser(completion: @escaping (Result<AppUser?, Error>) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            DispatchQueue.main.async { self.currentUser = nil }
            return completion(.success(nil))
        }
        db.collection("users").document(uid).getDocument { snap, error in
            if let error = error {
                return completion(.failure(error))
            }
            guard let snap = snap else {
                return completion(.success(nil))
            }
            guard let data = snap.data() else {
                let email = Auth.auth().currentUser?.email ?? "No Email Found"
                let name = Auth.auth().currentUser?.displayName ?? "No Name Found"
                let newUser = AppUser(id: uid, email: email, displayName: name, isActive: true)
                self.db.collection("users").document(uid).setData([
                    "id": uid,
                    "email": email,
                    "displayName": name,
                    "isActive": true
                ]) { e in
                    if let e = e {
                        return completion(.failure(e))
                    }
                    DispatchQueue.main.async { self.currentUser = newUser }
                    completion(.success(newUser))
                }
                return
            }
            guard let id = data["id"] as? String,
                  let email = data["email"] as? String,
                  let displayName = data["displayName"] as? String else {
                return completion(.failure(SimpleError(message: "No profile")))
            }
            let isActive = data["isActive"] as? Bool ?? true
            let user = AppUser(id: id, email: email, displayName: displayName, isActive: isActive)
            DispatchQueue.main.async { self.currentUser = user }
            completion(.success(user))
        }
    }

    func updateProfile(displayName: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            return completion(.success(()))
        }
        db.collection("users").document(uid).updateData(["displayName": displayName]) { error in
            if let error = error {
                return completion(.failure(error))
            } else {
                self.fetchCurrentAppUser { _ in
                    completion(.success(()))
                }
            }
        }
    }

    func signOut() -> Result<Void, Error> {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async { self.currentUser = nil }
            return .success(())
        } catch { return .failure(error) }
    }
}
