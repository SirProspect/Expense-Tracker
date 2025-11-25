//
//  TransactionModel.swift
//  Expense Tracker
//
//  Created by Hassan Iqbal on 11/1/25.
//

import Foundation

struct TransactionModel: Identifiable {
    var id: String? // document id
    var userid: String // document id
    var categoryid: String // document id
    var amount: Double
    var type: String
    var date: Date
    var note: String
}


