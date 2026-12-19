import Foundation

/// The host text field's traits as the keyboard reads them. Pure Foundation so
/// the policy can be checked by the command-line regression scripts; the
/// keyboard extension maps UIKit's UIKeyboardType / UITextContentType here.
struct InputFieldTraits: Equatable {
    enum Keyboard: Equatable {
        case text, email, url, number, webSearch
    }
    enum Content: Equatable {
        case unspecified, email, url, username, number
        /// Passwords, one-time codes and card numbers.
        case secret
    }

    var keyboard: Keyboard = .text
    var content: Content = .unspecified
    var secureEntry = false
    var autocorrectionDisabled = false
    var autocapitalizationDisabled = false
}

enum InputFieldKind: String, Equatable {
    case text, email, url, number, secret
}

/// What the keyboard may do in the focused field.
struct InputFieldPolicy: Equatable {
    let kind: InputFieldKind
    let allowsAutoCorrection: Bool
    let allowsAutoCapitalization: Bool

    /// Keys reach the host exactly as typed: no Telex/VNI or bilingual
    /// composition, glide, snippets, auto-correction, predictions, undo
    /// history, touch heatmap or learning.
    var literal: Bool { kind != .text }
    var allowsPredictions: Bool { kind == .text }
    var allowsLearning: Bool { kind == .text }
    /// Number-like fields open on the number layer.
    var startsWithNumbers: Bool { kind == .number }

    /// One-tap keys shown in the suggestion slot for this field.
    var quickKeys: [String] {
        switch kind {
        case .email: return ["@", ".", "_", "-", "@gmail.com", ".com", ".vn"]
        case .url: return ["/", ".", "-", "_", ".com", ".vn", "https://"]
        case .text, .number, .secret: return []
        }
    }

    /// Ordinary text: every typing feature follows the user's own settings.
    static let text = InputFieldPolicy(
        kind: .text, allowsAutoCorrection: true, allowsAutoCapitalization: true)

    static func resolve(_ traits: InputFieldTraits) -> InputFieldPolicy {
        let kind = resolveKind(traits)
        guard kind == .text else {
            return InputFieldPolicy(kind: kind, allowsAutoCorrection: false,
                                    allowsAutoCapitalization: false)
        }
        // In ordinary text the host app's own wishes still count: a field
        // that disables correction or capitalisation (code, search, names)
        // keeps Vietnamese composition but skips those automatic edits.
        return InputFieldPolicy(
            kind: .text,
            allowsAutoCorrection: !traits.autocorrectionDisabled,
            allowsAutoCapitalization: !traits.autocapitalizationDisabled)
    }

    private static func resolveKind(_ traits: InputFieldTraits) -> InputFieldKind {
        if traits.secureEntry { return .secret }
        // The content type describes the data and is more specific than the
        // keyboard type, which apps often leave at the default.
        switch traits.content {
        case .secret: return .secret
        case .email, .username: return .email
        case .url: return .url
        case .number: return .number
        case .unspecified: break
        }
        switch traits.keyboard {
        case .email: return .email
        case .url: return .url
        case .number: return .number
        case .text, .webSearch: return .text
        }
    }
}
