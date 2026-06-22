//
//  ContentView.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = DailyWinsStore()
    @State private var isShowingAddWin = false
    @State private var isLoadingWins = false
    @State private var loadingError: String?
    private let api = WinsAPI()

    private var groupedWins: [(date: Date, wins: [DailyWin])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: store.wins) { win in
            calendar.startOfDay(for: win.date)
        }

        return grouped.keys
            .sorted(by: >)
            .map { date in
                let wins = grouped[date, default: []].sorted { $0.date > $1.date }
                return (date, wins)
            }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                if store.wins.isEmpty {
                    if isLoadingWins {
                        ProgressView("Ładowanie sukcesów...")
                    } else {
                        EmptyWinsView {
                            isShowingAddWin = true
                        }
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
                        Label("Dodaj sukces", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddWin) {
                AddWinView { title, note, date in
                    store.add(title: title, note: note, date: date)
                    
                    Task {
                        do {
                            try await api.createWin(title: title, note: note, date: date)
                        } catch {
                            print("Błąd wysyłki do API: ", error)
                        }
                    }
                    print("Dodano sukces: ", title)
                }
                
            }
            .task {
                await loadWins()
            }
            .refreshable {
                await loadWins()
            }
            .alert("Nie udało się pobrać sukcesów", isPresented: hasLoadingError) {
                Button("OK", role: .cancel) {
                    loadingError = nil
                }
            } message: {
                Text(loadingError ?? "")
            }
        }
    }

    private var hasLoadingError: Binding<Bool> {
        Binding(
            get: { loadingError != nil },
            set: { isPresented in
                if isPresented == false {
                    loadingError = nil
                }
            }
        )
    }

    @MainActor
    private func loadWins() async {
        isLoadingWins = true
        defer {
            isLoadingWins = false
        }

        do {
            let wins = try await api.fetchWins()
            store.replace(with: wins)
        } catch {
            loadingError = error.localizedDescription
            print("Błąd pobierania z API:", error)
        }
    }

    private var winsList: some View {
        List {
            SummarySection(totalWins: store.winsFromThisWeek, todayWins: store.winsFromToday)
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)

            ForEach(groupedWins, id: \.date) { group in
                Section(dateTitle(for: group.date)) {
                    ForEach(group.wins) { win in
                        WinRow(win: win)
                            .swipeActions {
                                Button(role: .destructive) {
                                    store.delete(win)
                                } label: {
                                    Label("Usuń", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private func dateTitle(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "Dzisiaj"
        }

        if Calendar.current.isDateInYesterday(date) {
            return "Wczoraj"
        }

        return date.formatted(.dateTime.day().month(.wide).year())
    }
}

private struct SummarySection: View {
    let totalWins: Int
    let todayWins: Int

    var body: some View {
        HStack(spacing: 12) {
            SummaryTile(title: "W tym tyg", value: "\(totalWins)", symbol: "sparkles")
            SummaryTile(title: "Dzisiaj", value: "\(todayWins)", symbol: "sun.max.fill")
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

private struct WinRow: View {
    let win: DailyWin

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(win.title)
                    .font(.headline)

                Spacer()

                Text(win.date.formatted(.dateTime.hour().minute()))
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
                Text("Zapisz swój pierwszy sukces")
                    .font(.title2.bold())

                Text("Mały postęp też się liczy. Dodaj jedną rzecz, która dzisiaj poszła dobrze.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button {
                addAction()
            } label: {
                Label("Dodaj sukces", systemImage: "plus")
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
