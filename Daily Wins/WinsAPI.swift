import Foundation

final class WinsAPI {
    private let baseURL: URL = {
        #if DEBUG
        URL(string: "http://localhost:3000/api")!
        #else
        URL(string: "https://daily-wins-backend.vercel.app/api")!
        #endif
    }()

    func fetchWins() async throws -> [DailyWin] {
        let url = baseURL.appending(path: "wins")

        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode([WinResponse].self, from: data).map { response in
            DailyWin(
                remoteID: response.id,
                title: response.title,
                note: response.note ?? "",
                date: response.date,
                size: response.size ?? .medium
            )
        }
    }
    
    func createWin(title: String, note: String, date: Date, size: WinSize) async throws {
        let url = baseURL.appending(path: "wins")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = CreateWinRequest(title: title, note: note, date: date, size: size)
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        request.httpBody = try encoder.encode(body)
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
    }
}

struct CreateWinRequest: Codable {
    let title: String
    let note: String
    let date: Date
    let size: WinSize
}

private struct WinResponse: Decodable {
    let id: String
    let title: String
    let note: String?
    let date: Date
    let size: WinSize?

    enum CodingKeys: String, CodingKey {
        case id
        case mongoID = "_id"
        case title
        case note
        case date
        case size
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decodeIfPresent(String.self, forKey: .id)
            ?? container.decode(String.self, forKey: .mongoID)
        title = try container.decode(String.self, forKey: .title)
        note = try container.decodeIfPresent(String.self, forKey: .note)
        date = try container.decode(Date.self, forKey: .date)
        size = try container.decodeIfPresent(WinSize.self, forKey: .size)
    }
}
