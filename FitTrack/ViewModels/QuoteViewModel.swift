import Foundation

@MainActor
final class QuoteViewModel: ObservableObject {
    @Published var quoteText = "A short walk today still counts as progress."
    @Published var isLoading = false
    @Published var didFail = false

    private let quoteService = QuoteService()

    func loadQuote() async {
        isLoading = true
        didFail = false

        do {
            let quote = try await quoteService.fetchQuote()
            quoteText = quote.text
        } catch {
            quoteText = "Move a little, breathe deeply, and keep showing up."
            didFail = true
        }

        isLoading = false
    }
}
