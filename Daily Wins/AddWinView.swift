//
//  AddWinView.swift
//  Daily Wins
//
//  Created by Michal Zmuda on 07/06/2026.
//

import SwiftUI

struct AddWinView: View {
    @Environment(\.dismiss) private var dismiss

    let onSave: (String, String, Date) -> Void

    @State private var title = ""
    @State private var note = ""
    @State private var date = Date()

    private var canSave: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Sukces") {
                    TextField("Co udało Ci się dzisiaj zrobić?", text: $title, axis: .vertical)
                        .lineLimit(1...3)

                    TextField("Dodaj krótki kontekst (opcjonalnie)", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Data") {
                    DatePicker("Kiedy?", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("Nowy sukces")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        onSave(title, note, date)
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
        AddWinView { _, _, _ in }
    }
}
