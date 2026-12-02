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
    var size: WinSize

    var listID: String {
        remoteID ?? id.uuidString
    }

    init(id: UUID = UUID(), remoteID: String? = nil, title: String, note: String = "", date: Date = .now, size: WinSize = .medium) {
        self.id = id
        self.remoteID = remoteID
        self.title = title
        self.note = note
        self.date = date
        self.size = size
    }

    enum CodingKeys: String, CodingKey {
        case id
        case remoteID
        case title
        case note
        case date
        case size
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        remoteID = try container.decodeIfPresent(String.self, forKey: .remoteID)
        title = try container.decode(String.self, forKey: .title)
        note = try container.decode(String.self, forKey: .note)
        date = try container.decode(Date.self, forKey: .date)
        size = try container.decodeIfPresent(WinSize.self, forKey: .size) ?? .medium
    }
}

enum WinSize: String, Codable, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String {
        rawValue
    }

    var displayName: String {
        switch self {
        case .small:
            return L10n.text(.smallWin)
        case .medium:
            return L10n.text(.mediumWin)
        case .large:
            return L10n.text(.largeWin)
        }
    }

    var symbolName: String {
        switch self {
        case .small:
            return "circle.fill"
        case .medium:
            return "circle.lefthalf.filled"
        case .large:
            return "circle.inset.filled"
        }
    }
}
