//
//  AddWinView.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import SwiftUI

struct AddWinView: View {
    @Environment(\.dismiss) private var dismiss

    let onSave: (String, String, Date, WinSize) -> Void

    @State private var title = ""
    @State private var note = ""
    @State private var date = Date()
    @State private var size: WinSize = .medium

    private var canSave: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.text(.winSection)) {
                    TextField(L10n.text(.winTitlePlaceholder), text: $title, axis: .vertical)
                        .lineLimit(1...3)

                    TextField(L10n.text(.winNotePlaceholder), text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section(L10n.text(.winSizeSection)) {
                    Picker(L10n.text(.winSizePicker), selection: $size) {
                        ForEach(WinSize.allCases) { size in
                            Text(size.displayName)
                                .tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(L10n.text(.dateSection)) {
                    DatePicker(L10n.text(.whenDate), selection: $date, displayedComponents: [.date])
                }
            }
            .navigationTitle(L10n.text(.newWinTitle))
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
                    .disabled(canSave == false)
                }
            }
        }
    }
}

struct AddWinView_Previews: PreviewProvider {
    static var previews: some View {
        AddWinView { _, _, _, _ in }
    }
}
