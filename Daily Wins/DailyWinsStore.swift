//
//  DailyWinsStore.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import Foundation

final class DailyWinsStore: ObservableObject {
    @Published private(set) var wins: [DailyWin] = [] {
        didSet {
            save()
        }
    }

    private let storageKey = "daily-wins"

    init() {
        load()
    }

    var winsFromToday: Int {
        wins.filter { Calendar.current.isDateInToday($0.date) }.count
    }
    
    var winsFromThisWeek: Int {
        guard let weekInterval = Calendar.current.dateInterval(of: .weekOfYear, for: Date()) else {
            return 0
        }
        
        return wins.filter { weekInterval.contains($0.date) }.count
    }
    
    func add(title: String, note: String, date: Date) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedTitle.isEmpty == false else {
            return
        }

        wins.append(DailyWin(title: trimmedTitle, note: trimmedNote, date: date))
        wins.sort { $0.date > $1.date }
    }

    func replace(with wins: [DailyWin]) {
        self.wins = wins.sorted { $0.date > $1.date }
    }

    func delete(_ win: DailyWin) {
        wins.removeAll { $0.id == win.id }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return
        }

        do {
            wins = try JSONDecoder().decode([DailyWin].self, from: data)
            wins.sort { $0.date > $1.date }
        } catch {
            wins = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(wins)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Could not save daily wins: \(error.localizedDescription)")
        }
    }
}
