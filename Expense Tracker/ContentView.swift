//
//  ContentView.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/12/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var auth = AuthService.shared
    @State private var isLoaded = false

    var body: some View {
        NavigationView {
            Group {
                if !isLoaded {
                    ProgressView()
                } else if auth.currentUser == nil {
                    AuthView()
                } else {
                    MainTabView()
                }
            }
        }
        .onAppear {
            auth.fetchCurrentAppUser { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let user):
                        auth.currentUser = user
                    case .failure(_):
                        auth.currentUser = nil
                    }
                    self.isLoaded = true
                }
            }
        }
    }
}

#Preview { ContentView() }
