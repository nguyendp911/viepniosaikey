import UIKit

/// What the host text field looked like when the keyboard showed AI
/// suggestions. A suggestion may only be applied while the host field is still
/// exactly in this state; any change means the conversation moved on.
struct HostTextSnapshot: Equatable {
    let document: UUID
    let before: String?
    let after: String?
    let selection: String?

    init(_ proxy: UITextDocumentProxy) {
        document = proxy.documentIdentifier
        before = proxy.documentContextBeforeInput
        after = proxy.documentContextAfterInput
        selection = proxy.selectedText
    }
}
