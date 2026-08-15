import Foundation

struct Quote: Equatable {
    let text: String
}

enum QuoteServiceError: Error {
    case invalidURL
    case invalidResponse
}

struct QuoteService {
    func fetchQuote() async throws -> Quote {
        guard let url = URL(string: "https://dummyjson.com/quotes/random") else {
            throw QuoteServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw QuoteServiceError.invalidResponse
        }

        let apiQuote = try JSONDecoder().decode(DummyQuote.self, from: data)
        return Quote(text: apiQuote.quote)
    }
}

private struct DummyQuote: Decodable {
    let quote: String
}
