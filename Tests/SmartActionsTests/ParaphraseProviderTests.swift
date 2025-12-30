import XCTest
@testable import SmartActionsCore

final class ParaphraseProviderTests: XCTestCase {
    func test_register_toyProvider_and_paraphrase() {
        let toy = ToyParaphraseProvider()
        ModelManager.shared.registerParaphraseProvider(toy)

        let input = "This is a very long sentence that is really just a test of the paraphrase provider."
        let out = ModelManager.shared.paraphrase(text: input, maxLength: 8, tone: nil)

        XCTAssertTrue(out.count > 0)
        XCTAssertFalse(out.lowercased().contains("very")) // filler word removed by toy provider

        ModelManager.shared.unregisterParaphraseProvider()
    }
}
