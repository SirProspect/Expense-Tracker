//
//  AuthView.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/7/25.
//

import SwiftUI

struct AuthView: View {
    
    @StateObject private var authService = AuthService.shared
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var displayName: String = ""
    @State private var isSignUp: Bool = false
    @State private var errorMessage: String = ""
    @State private var isLoading: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text(isSignUp ? "Sign Up" : "Sign In")
                .font(.largeTitle)
                .bold()
                .padding(.top, 50)
            
            if isSignUp {
                TextField("Name", text: $displayName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
            }
            
            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding(.horizontal)
            
            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding(.horizontal)
            }
            
            Button(action: {
                if isSignUp {
                    signUp()
                } else {
                    signIn()
                }
            }) {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                } else {
                    Text(isSignUp ? "Sign Up" : "Sign In")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal)
            .disabled(isLoading)
            
            Button(action: {
                isSignUp.toggle()
                errorMessage = ""
            }) {
                Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
            .padding(.top)
            
            Spacer()
        }
    }
    
    private func signIn() {
        isLoading = true
        errorMessage = ""
        
        authService.login(email: email, password: password) { result in
            isLoading = false
            switch result {
            case .success(_):
                break
            case .failure(let error):
                errorMessage = getErrorMessage(error)
            }
        }
    }
    
    private func signUp() {
        guard !displayName.isEmpty else {
            errorMessage = "Please enter your name"
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        authService.signUp(email: email, password: password, displayName: displayName) { result in
            isLoading = false
            switch result {
            case .success(_):
                break
            case .failure(let error):
                errorMessage = getErrorMessage(error)
            }
        }
    }
    
    private func getErrorMessage(_ error: Error) -> String {
        let errorMessage = error.localizedDescription.lowercased()
        if errorMessage.contains("invalid") && errorMessage.contains("email") {
            return "Invalid email address"
        }
        return error.localizedDescription
    }
}

struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        AuthView()
    }
}

