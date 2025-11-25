//
//  AppUser.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/12/25.
//

import Foundation
import FirebaseFirestore

struct AppUser: Identifiable, Codable {
    var id: String? // document id
    let email: String
    var displayName: String
    var isActive: Bool = true
}


