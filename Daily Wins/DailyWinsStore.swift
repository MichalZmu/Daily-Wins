//
//  DailyWinsStore.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import Foundation

@MainActor
final class DailyWinsStore: ObservableObject {
    @Published private(set) var wins: [DailyWin] = [] {
        didSet {
            save()
        }
    }

    #if DEBUG
    private let storageKey = "daily-wins-demo-v1"
    #else
    private let storageKey = "daily-wins"
    #endif

    init() {
        load()
        #if DEBUG
        if UserDefaults.standard.data(forKey: storageKey) == nil {
            wins = Self.sampleWins()
        }
        #endif
    }

    #if DEBUG
    private static func sampleWins() -> [DailyWin] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        guard let currentMonth = calendar.dateInterval(of: .month, for: today)?.start else {
            return []
        }

        let examples: [(title: String, note: String, size: WinSize)] = [
            ("Started the day with a walk", "Enjoyed some fresh air before work.", .small),
            ("Finished a challenging task", "Stayed focused and completed the work I had been putting off.", .large),
            ("Read a chapter of a book", "Made time to learn something new.", .small),
            ("Cooked a healthy dinner", "Tried a new recipe with fresh vegetables.", .medium),
            ("Completed a workout", "Kept my promise to move today.", .medium),
            ("Helped a teammate", "Worked through a tricky problem together.", .medium),
            ("Reached a personal milestone", "Small steps over several weeks finally paid off.", .large),
            ("Called a friend", "Had a lovely conversation and caught up on life.", .small),
            ("Learned a new skill", "Practiced something unfamiliar and made progress.", .medium),
            ("Made time to rest", "Took a proper break and came back with more energy.", .small),
            ("Finished a personal project", "Turned an idea into something I can share.", .large),
            ("Organized my workspace", "Cleared the clutter and made tomorrow easier.", .small)
        ]
        let monthlyCounts = [2, 5, 0, 8, 3, 12, 6, 18, 4, 10, 7, 6]

        return monthlyCounts.enumerated().flatMap { monthIndex, count -> [DailyWin] in
            guard let month = calendar.date(byAdding: .month, value: monthIndex - 11, to: currentMonth),
                  let days = calendar.range(of: .day, in: .month, for: month) else {
                return []
            }

            let availableDays = monthIndex == 11 ? calendar.component(.day, from: today) : days.count
            return (0..<count).compactMap { index in
                let dayOffset = count > 1 ? index * (availableDays - 1) / (count - 1) : 0
                guard let date = calendar.date(byAdding: .day, value: dayOffset, to: month) else {
                    return nil
                }
                let example = examples[(monthIndex + index) % examples.count]
                return DailyWin(title: example.title, note: example.note, date: date, size: example.size)
            }
        }
        .sorted { $0.date > $1.date }
    }
    #endif

    var winsFromToday: Int {
        wins.filter { Calendar.current.isDateInToday($0.date) }.count
    }
    
    var winsFromThisWeek: Int {
        guard let weekInterval = Calendar.current.dateInterval(of: .weekOfYear, for: Date()) else {
            return 0
        }
        
        return wins.filter { weekInterval.contains($0.date) }.count
    }

    var winsFromCurrentMonth: Int {
        guard let monthInterval = Calendar.current.dateInterval(of: .month, for: Date()) else {
            return 0
        }

        return wins.filter { monthInterval.contains($0.date) }.count
    }

    var monthlyStats: [MonthlyWinsStat] {
        let calendar = Calendar.current
        let currentMonth = calendar.dateInterval(of: .month, for: Date())?.start ?? calendar.startOfDay(for: Date())

        let months = (0..<12).compactMap { offset in
            calendar.date(byAdding: .month, value: -offset, to: currentMonth)
        }.reversed()

        let winsByMonth = Dictionary(grouping: wins) { win in
            calendar.dateInterval(of: .month, for: win.date)?.start ?? calendar.startOfDay(for: win.date)
        }

        return months.map { month in
            MonthlyWinsStat(month: month, count: winsByMonth[month, default: []].count)
        }
    }
    
    func add(title: String, note: String, date: Date, size: WinSize) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedTitle.isEmpty == false else {
            return
        }

        let newWin = DailyWin(title: trimmedTitle, note: trimmedNote, date: Calendar.current.startOfDay(for: date), size: size)
        wins = (wins + [newWin]).sorted { $0.date > $1.date }
    }

    func replace(with wins: [DailyWin]) {
        self.wins = wins.sorted { $0.date > $1.date }
    }

    func delete(_ win: DailyWin) {
        wins.removeAll { isSameWin($0, as: win) }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return
        }

        do {
            wins = try JSONDecoder().decode([DailyWin].self, from: data)
                .sorted { $0.date > $1.date }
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
    
    func update(_ win: DailyWin, title: String, note: String, date: Date, size: WinSize) {
        guard let index = wins.firstIndex(where: { isSameWin($0, as: win) }) else {
            return
        }

        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedTitle.isEmpty == false else {
            return
        }
        
        var updatedWins = wins
        updatedWins[index] = DailyWin(
            id: win.id,
            remoteID: win.remoteID,
            title: trimmedTitle,
            note: trimmedNote,
            date: Calendar.current.startOfDay(for: date),
            size: size
        )
        wins = updatedWins.sorted { $0.date > $1.date }
    }

    private func isSameWin(_ lhs: DailyWin, as rhs: DailyWin) -> Bool {
        if let lhsRemoteID = lhs.remoteID, let rhsRemoteID = rhs.remoteID {
            return lhsRemoteID == rhsRemoteID
        }

        return lhs.id == rhs.id
    }
}

struct MonthlyWinsStat: Identifiable, Equatable {
    let month: Date
    let count: Int

    var id: Date {
        month
    }
}
