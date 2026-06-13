//
//  DailyWin.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import Foundation

struct DailyWin: Identifiable, Codable, Equatable {
    let id: UUID
    var remoteID: String?
    var title: String
    var note: String
    var date: Date

    init(id: UUID = UUID(), remoteID: String? = nil, title: String, note: String = "", date: Date = .now) {
        self.id = id
        self.remoteID = remoteID
        self.title = title
        self.note = note
        self.date = date
    }
}
