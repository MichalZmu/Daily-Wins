//
//  EditWinView.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 23/06/2026.
//
import SwiftUI

struct EditWinView: View {
    @Environment(\.dismiss) private var dismiss
    
    let win: DailyWin
    let onSave: (String, String, Date, WinSize) -> Void
    
    @State private var title: String
    @State private var note: String
    @State private var date: Date
    @State private var size: WinSize
    
    init(
        win: DailyWin,
        onSave: @escaping (String, String, Date, WinSize) -> Void
    ) {
        self.win = win
        self.onSave = onSave
        
        _title = State(initialValue: win.title)
        _note = State(initialValue: win.note)
        _date = State(initialValue: win.date)
        _size = State(initialValue: win.size)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.text(.winSection)) {
                    TextField(L10n.text(.titleField), text: $title)
                    
                    TextField(L10n.text(.noteField), text: $note, axis: .vertical)
                        .lineLimit(3...6)
                    
                    Picker(L10n.text(.sizeField), selection: $size) {
                        ForEach(WinSize.allCases) { size in
                            Text(size.displayName)
                                .tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    DatePicker(L10n.text(.dateSection), selection: $date, displayedComponents: [.date])
                }
            }
            .navigationTitle(L10n.text(.editWinTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.text(.cancel)) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.text(.save)) {
                        onSave(title, note, date, size)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
