//
//  ContentView.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import SwiftUI
import Charts

struct ContentView: View {
    @StateObject private var store = DailyWinsStore()
    @State private var isShowingAddWin = false
    @State private var winToEdit: DailyWin?
    @State private var rewardMessage: String?

    private var groupedWins: [WinsGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: store.wins) { win in
            calendar.startOfDay(for: win.date)
        }

        return grouped.keys
            .sorted(by: >)
            .map { date in
                let wins = grouped[date, default: []].sorted { $0.date > $1.date }
                return WinsGroup(date: date, wins: wins)
            }
    }

    var body: some View {
        ZStack {
            TabView {
                winsTab
                    .tabItem {
                        Label(L10n.text(.winsTab), systemImage: "trophy.fill")
                    }

                StatsView(
                    monthlyStats: store.monthlyStats,
                    currentMonthWins: store.winsFromCurrentMonth
                )
                    .tabItem {
                        Label(L10n.text(.statisticsTab), systemImage: "chart.bar.fill")
                    }
            }

            if let rewardMessage {
                RewardBanner(message: rewardMessage)
                    .transition(.scale(scale: 0.88).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .sheet(isPresented: $isShowingAddWin) {
            AddWinView { title, note, date, size in
                store.add(title: title, note: note, date: date, size: size)
                showReward()
                print("Dodano sukces: ", title)
            }
            
        }
        .sheet(item: $winToEdit) { win in
            EditWinView(win: win) { title, note, date, size in
                store.update(win, title: title, note: note, date: date, size: size)
                
            }
        }
    }

    private func showReward() {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
            rewardMessage = L10n.randomReward
        }

        Task {
            try? await Task.sleep(for: .seconds(2.6))
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.22)) {
                    rewardMessage = nil
                }
            }
        }
    }

    private var winsTab: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                if store.wins.isEmpty {
                    EmptyWinsView {
                        isShowingAddWin = true
                    }
                } else {
                    winsList
                }
            }
            .navigationTitle("Daily Wins")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingAddWin = true
                    } label: {
                        Label(L10n.text(.addWin), systemImage: "plus.circle.fill")
                    }
                }
            }
        }
    }

    private var winsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                SummarySection(totalWins: store.winsFromThisWeek, todayWins: store.winsFromToday)

                ForEach(groupedWins) { group in
                    WinsDaySection(
                        title: dateTitle(for: group.date),
                        wins: group.wins,
                        editAction: { winToEdit = $0 },
                        deleteAction: store.delete
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    private func dateTitle(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return L10n.text(.today)
        }

        if Calendar.current.isDateInYesterday(date) {
            return L10n.text(.yesterday)
        }

        return date.formatted(.dateTime.day().month(.wide).year())
    }
}

private struct WinsGroup: Identifiable {
    let date: Date
    let wins: [DailyWin]

    var id: Date {
        date
    }
}

private struct RewardBanner: View {
    let message: String

    var body: some View {
        VStack {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.headline)

                Text(message)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.86, green: 0.62, blue: 0.13),
                        .orange
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: Capsule()
            )
            .shadow(color: .orange.opacity(0.28), radius: 16, y: 8)
            .padding(.top, 18)

            Spacer()
        }
        .padding(.horizontal, 20)
        .allowsHitTesting(false)
    }
}

private struct SummarySection: View {
    let totalWins: Int
    let todayWins: Int

    var body: some View {
        HStack(spacing: 12) {
            SummaryTile(title: L10n.text(.thisWeek), value: "\(totalWins)", symbol: "sparkles")
            SummaryTile(title: L10n.text(.todaySummary), value: "\(todayWins)", symbol: "sun.max.fill")
        }
    }
}

private struct SummaryTile: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.orange)
                .frame(width: 32, height: 32)
                .background(.orange.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2.bold())
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct WinsDaySection: View {
    let title: String
    let wins: [DailyWin]
    let editAction: (DailyWin) -> Void
    let deleteAction: (DailyWin) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(wins.indices, id: \.self) { index in
                    let win = wins[index]

                    HStack(alignment: .center, spacing: 8) {
                        WinRow(win: win)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editAction(win)
                            }

                        Menu {
                            Button {
                                editAction(win)
                            } label: {
                                Label(L10n.text(.edit), systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                deleteAction(win)
                            } label: {
                                Label(L10n.text(.delete), systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .frame(width: 36, height: 36)
                        }
                        .accessibilityLabel(L10n.text(.winOptions))
                    }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 4)
                        .contextMenu {
                            Button {
                                editAction(win)
                            } label: {
                                Label(L10n.text(.edit), systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                deleteAction(win)
                            } label: {
                                Label(L10n.text(.delete), systemImage: "trash")
                            }
                        }

                    if index < wins.count - 1 {
                        Divider()
                            .padding(.leading, 14)
                    }
                }
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 8))
        }
    }
}

private struct WinRow: View {
    let win: DailyWin

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(win.title)
                    .font(.headline)

                Spacer()

                WinSizeBadge(size: win.size)
            }

            if win.note.isEmpty == false {
                Text(win.note)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct WinSizeBadge: View {
    let size: WinSize

    var body: some View {
        Label(size.displayName, systemImage: size.symbolName)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.12), in: Capsule())
    }

    private var color: Color {
        switch size {
        case .small:
            return .green
        case .medium:
            return .yellow
        case .large:
            return Color(red: 0.86, green: 0.62, blue: 0.13)
        }
    }
}

private struct StatsView: View {
    let monthlyStats: [MonthlyWinsStat]
    let currentMonthWins: Int

    private var bestMonth: MonthlyWinsStat? {
        monthlyStats.max { $0.count < $1.count }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            SummaryTile(title: L10n.text(.currentMonth), value: "\(currentMonthWins)", symbol: "calendar")
                            SummaryTile(title: L10n.text(.best), value: "\(bestMonth?.count ?? 0)", symbol: "chart.bar.fill")
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            Text(L10n.text(.monthlyWins))
                                .font(.headline)

                            if monthlyStats.allSatisfy({ $0.count == 0 }) {
                                EmptyStatsView()
                            } else {
                                Chart(monthlyStats) { stat in
                                    BarMark(
                                        x: .value(L10n.text(.monthAxis), stat.month, unit: .month),
                                        y: .value(L10n.text(.winsAxis), stat.count)
                                    )
                                    .foregroundStyle(.orange)
                                    .cornerRadius(4)
                                }
                                .chartXAxis {
                                    AxisMarks(values: .stride(by: .month)) { value in
                                        AxisGridLine()
                                        AxisValueLabel(format: .dateTime.month(.abbreviated))
                                    }
                                }
                                .chartYAxis {
                                    AxisMarks(position: .leading, values: .automatic(minimumStride: 1))
                                }
                                .chartYScale(domain: 0...max(bestMonth?.count ?? 0, 1))
                                .frame(height: 260)
                            }
                        }
                        .padding(16)
                        .background(.background, in: RoundedRectangle(cornerRadius: 8))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle(L10n.text(.statisticsTab))
        }
    }
}

private struct EmptyStatsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)

            Text(L10n.text(.noChartData))
                .font(.headline)

            Text(L10n.text(.noChartDataMessage))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 220)
    }
}

private struct EmptyWinsView: View {
    let addAction: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
                .frame(width: 96, height: 96)
                .background(.orange.opacity(0.14), in: Circle())

            VStack(spacing: 8) {
                Text(L10n.text(.firstWinTitle))
                    .font(.title2.bold())

                Text(L10n.text(.firstWinMessage))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button {
                addAction()
            } label: {
                Label(L10n.text(.addWin), systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 40)
        }
        .padding()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
