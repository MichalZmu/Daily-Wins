# Daily Wins

Daily Wins is a native iOS app for recording everyday achievements and seeing how small steps add up over time. Built with SwiftUI, it combines a daily journal with simple progress statistics.

## Features

- **Record achievements:** add a title, an optional note, a date, and a win size (small, medium, or large).
- **Manage your journal:** edit entries by tapping them, or use the options menu to edit or delete a win.
- **Browse by day:** entries are grouped by date, with the most recent days first and dedicated labels for today and yesterday.
- **Track progress:** see today's and this week's totals, plus a monthly bar chart covering the last 12 months, the current month's total, and the highest monthly count in that period.
- **Celebrate progress:** an animated encouragement banner appears after adding a win.
- **Use the app offline:** entries are saved locally and restored on the next launch.
- **English and Polish interface:** labels follow the app's preferred localization, with English as the fallback.

## Requirements

- macOS with Xcode 16.4 or later and an iOS 18.5 or later SDK.
- An iPhone or iPad simulator, or a physical device running iOS/iPadOS 18.5 or later.
- An Apple development team configured in Xcode when running on a physical device.

The project uses Swift 5 language mode and Apple's SwiftUI, Swift Charts, and Foundation frameworks. No third-party dependencies are required.

## Getting Started

1. Clone or download this repository.
2. Open `Daily Wins.xcodeproj` in Xcode:

   ```sh
   open "Daily Wins.xcodeproj"
   ```

3. Select the **Daily Wins** scheme.
4. Choose an iPhone or iPad simulator. To use a physical device, select your development team under **Signing & Capabilities** and adjust the bundle identifier if needed.
5. Press **Command-R** to build and run.

The current interface works entirely with local data, so no backend setup is needed to run the app.

## Using the App

1. On the **Wins** tab, tap the plus button or the empty-state **Add win** button.
2. Enter a nonempty title, optionally add a note, choose a size and date, and tap **Save**.
3. Tap an existing win to edit it. Use its ellipsis menu or long-press context menu to delete it.
4. Open **Stats** to review your monthly progress.

## Local Storage and Demo Data

`DailyWinsStore` encodes entries as JSON and stores them in `UserDefaults`. Changes are saved automatically. Dates are normalized to the start of the selected day using the current calendar.

| Build configuration | Storage key | Initial data |
| --- | --- | --- |
| Debug | `daily-wins-demo-v1` | Sample wins spanning the last 12 months when no saved data exists |
| Release | `daily-wins` | Empty until the first win is added |

Debug and Release builds use separate storage keys. Demo entries are written in English and remain in English regardless of the interface language. Local entries are removed when the app's data is cleared; cloud synchronization is not currently connected to the interface.

## Project Structure

```text
Daily Wins/
├── Daily_WinsApp.swift   # App entry point
├── ContentView.swift     # Wins list, summaries, statistics, and reward banner
├── AddWinView.swift      # New-entry form
├── EditWinView.swift     # Existing-entry form
├── DailyWin.swift        # Entry model and win-size categories
├── DailyWinsStore.swift  # Observable state, local persistence, and statistics
├── WinsAPI.swift         # Standalone HTTP client
└── Assets.xcassets/      # App icon and color assets
AppLanguage.swift        # Runtime English and Polish UI text
en.lproj/                # English localization resources
pl.lproj/                # Polish localization resources
Daily Wins.xcodeproj/    # Xcode project and shared scheme
```

## API Client

`WinsAPI.swift` contains an asynchronous `URLSession` client for fetching and creating wins. It is not currently called by the app's views or local store. Backend source code is not included in this repository.

The base URL is selected at compile time:

| Build configuration | Base URL |
| --- | --- |
| Debug | `http://localhost:3000/api` |
| Release | `https://daily-wins-backend.vercel.app/api` |

The client supports:

- `GET /wins`: expects a JSON array with a string `id` or `_id`, a `title`, an ISO 8601 `date`, an optional `note`, and an optional `size`. Missing notes become empty strings; missing sizes default to `medium`.
- `POST /wins`: sends `title`, `note`, an ISO 8601 `date`, and `size` (`small`, `medium`, or `large`) as JSON.

If connecting the client to the interface, configure the base URL in `WinsAPI.swift` for your backend. On a physical device, `localhost` refers to the device itself; use an address reachable from the device for a development server. Remote update and delete operations are not implemented in the client.

## Validation

The repository currently has no automated test target. To check changes manually, build and run the app, add/edit/delete a win, relaunch to verify persistence, and check that the summaries and monthly chart reflect the entries. To check localization, run the scheme with **App Language** set to English and then Polish under **Edit Scheme → Run → Options**.
