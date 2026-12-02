import Foundation

enum L10n {
    static func text(_ key: AppText) -> String {
        switch currentLanguageCode {
        case "pl":
            return key.polish
        default:
            return key.english
        }
    }

    private static var currentLanguageCode: String {
        let preferredLocalization = Bundle.main.preferredLocalizations.first
        let preferredLanguage = Locale.preferredLanguages.first

        return preferredLocalization
            ?? preferredLanguage?.split(separator: "-").first.map(String.init)
            ?? "en"
    }
}

enum AppText: String {
    case winsTab
    case statisticsTab
    case addWin
    case today
    case yesterday
    case thisWeek
    case todaySummary
    case edit
    case delete
    case winOptions
    case currentMonth
    case best
    case monthlyWins
    case monthAxis
    case winsAxis
    case noChartData
    case noChartDataMessage
    case firstWinTitle
    case firstWinMessage
    case winSection
    case winTitlePlaceholder
    case winNotePlaceholder
    case winSizeSection
    case winSizePicker
    case dateSection
    case whenDate
    case newWinTitle
    case cancel
    case save
    case titleField
    case noteField
    case sizeField
    case editWinTitle
    case smallWin
    case mediumWin
    case largeWin
    case rewardGoodJob
    case rewardKeepGoing
    case rewardNiceWin
    case rewardGreatProgress
}

private extension AppText {
    var polish: String {
        switch self {
        case .winsTab:
            return "Sukcesy"
        case .statisticsTab:
            return "Statystyki"
        case .addWin:
            return "Dodaj sukces"
        case .today:
            return "Dzisiaj"
        case .yesterday:
            return "Wczoraj"
        case .thisWeek:
            return "W tym tyg"
        case .todaySummary:
            return "Dzisiaj"
        case .edit:
            return "Edytuj"
        case .delete:
            return "Usuń"
        case .winOptions:
            return "Opcje sukcesu"
        case .currentMonth:
            return "Ten miesiąc"
        case .best:
            return "Najlepszy"
        case .monthlyWins:
            return "Sukcesy miesięcznie"
        case .monthAxis:
            return "Miesiąc"
        case .winsAxis:
            return "Sukcesy"
        case .noChartData:
            return "Brak danych do wykresu"
        case .noChartDataMessage:
            return "Dodaj pierwszy sukces, a statystyki pojawią się tutaj."
        case .firstWinTitle:
            return "Zapisz swój pierwszy sukces"
        case .firstWinMessage:
            return "Mały postęp też się liczy. Dodaj jedną rzecz, która dzisiaj poszła dobrze."
        case .winSection:
            return "Sukces"
        case .winTitlePlaceholder:
            return "Co udało Ci się dzisiaj zrobić?"
        case .winNotePlaceholder:
            return "Dodaj krótki kontekst (opcjonalnie)"
        case .winSizeSection:
            return "Wielkość sukcesu"
        case .winSizePicker:
            return "Wielkość sukcesu"
        case .dateSection:
            return "Data"
        case .whenDate:
            return "Kiedy?"
        case .newWinTitle:
            return "Nowy sukces"
        case .cancel:
            return "Anuluj"
        case .save:
            return "Zapisz"
        case .titleField:
            return "Tytuł"
        case .noteField:
            return "Notatka"
        case .sizeField:
            return "Wielkość"
        case .editWinTitle:
            return "Edytuj sukces"
        case .smallWin:
            return "Mały"
        case .mediumWin:
            return "Średni"
        case .largeWin:
            return "Duży"
        case .rewardGoodJob:
            return "Dobra robota!"
        case .rewardKeepGoing:
            return "Tak trzymać!"
        case .rewardNiceWin:
            return "Świetny sukces!"
        case .rewardGreatProgress:
            return "Piękny postęp!"
        }
    }

    var english: String {
        switch self {
        case .winsTab:
            return "Wins"
        case .statisticsTab:
            return "Stats"
        case .addWin:
            return "Add win"
        case .today:
            return "Today"
        case .yesterday:
            return "Yesterday"
        case .thisWeek:
            return "This week"
        case .todaySummary:
            return "Today"
        case .edit:
            return "Edit"
        case .delete:
            return "Delete"
        case .winOptions:
            return "Win options"
        case .currentMonth:
            return "This month"
        case .best:
            return "Best"
        case .monthlyWins:
            return "Monthly wins"
        case .monthAxis:
            return "Month"
        case .winsAxis:
            return "Wins"
        case .noChartData:
            return "No chart data"
        case .noChartDataMessage:
            return "Add your first win and statistics will appear here."
        case .firstWinTitle:
            return "Save your first win"
        case .firstWinMessage:
            return "Small progress counts too. Add one thing that went well today."
        case .winSection:
            return "Win"
        case .winTitlePlaceholder:
            return "What did you accomplish today?"
        case .winNotePlaceholder:
            return "Add short context (optional)"
        case .winSizeSection:
            return "Win size"
        case .winSizePicker:
            return "Win size"
        case .dateSection:
            return "Date"
        case .whenDate:
            return "When?"
        case .newWinTitle:
            return "New win"
        case .cancel:
            return "Cancel"
        case .save:
            return "Save"
        case .titleField:
            return "Title"
        case .noteField:
            return "Note"
        case .sizeField:
            return "Size"
        case .editWinTitle:
            return "Edit win"
        case .smallWin:
            return "Small"
        case .mediumWin:
            return "Medium"
        case .largeWin:
            return "Large"
        case .rewardGoodJob:
            return "Good job!"
        case .rewardKeepGoing:
            return "Keep it up!"
        case .rewardNiceWin:
            return "Great win!"
        case .rewardGreatProgress:
            return "Nice progress!"
        }
    }
}

extension L10n {
    static var randomReward: String {
        [
            text(.rewardGoodJob),
            text(.rewardKeepGoing),
            text(.rewardNiceWin),
            text(.rewardGreatProgress)
        ].randomElement() ?? text(.rewardGoodJob)
    }
}
