import Foundation

@main
struct VerifyInputField {
    static func main() {
        func check(_ name: String, _ traits: InputFieldTraits,
                   kind: InputFieldKind, literal: Bool,
                   autoCorrect: Bool, autoCapital: Bool,
                   numbers: Bool = false, quickKey: String? = nil) {
            let policy = InputFieldPolicy.resolve(traits)
            guard policy.kind == kind,
                  policy.literal == literal,
                  policy.allowsAutoCorrection == autoCorrect,
                  policy.allowsAutoCapitalization == autoCapital,
                  policy.allowsPredictions == !literal,
                  policy.allowsLearning == !literal,
                  policy.startsWithNumbers == numbers,
                  quickKey.map { policy.quickKeys.contains($0) } ?? policy.quickKeys.isEmpty
            else {
                fatalError("InputField: \(name) -> \(policy)")
            }
            print("PASS [InputField] \(name) -> \(policy.kind.rawValue)")
        }

        check("default chat field", InputFieldTraits(),
              kind: .text, literal: false, autoCorrect: true, autoCapital: true)
        check("web search keeps Vietnamese", InputFieldTraits(keyboard: .webSearch),
              kind: .text, literal: false, autoCorrect: true, autoCapital: true)
        check("host disables correction", InputFieldTraits(autocorrectionDisabled: true),
              kind: .text, literal: false, autoCorrect: false, autoCapital: true)
        check("host disables capitalisation", InputFieldTraits(autocapitalizationDisabled: true),
              kind: .text, literal: false, autoCorrect: true, autoCapital: false)

        check("email keyboard", InputFieldTraits(keyboard: .email),
              kind: .email, literal: true, autoCorrect: false, autoCapital: false, quickKey: "@")
        check("email content on default keyboard", InputFieldTraits(content: .email),
              kind: .email, literal: true, autoCorrect: false, autoCapital: false, quickKey: ".com")
        check("username", InputFieldTraits(content: .username),
              kind: .email, literal: true, autoCorrect: false, autoCapital: false, quickKey: "@")
        check("URL keyboard", InputFieldTraits(keyboard: .url),
              kind: .url, literal: true, autoCorrect: false, autoCapital: false, quickKey: "/")
        check("URL content", InputFieldTraits(content: .url),
              kind: .url, literal: true, autoCorrect: false, autoCapital: false, quickKey: "https://")

        check("number pad", InputFieldTraits(keyboard: .number),
              kind: .number, literal: true, autoCorrect: false, autoCapital: false, numbers: true)
        check("telephone content", InputFieldTraits(content: .number),
              kind: .number, literal: true, autoCorrect: false, autoCapital: false, numbers: true)

        check("one-time code", InputFieldTraits(content: .secret),
              kind: .secret, literal: true, autoCorrect: false, autoCapital: false)
        check("secure entry wins over email", InputFieldTraits(keyboard: .email, secureEntry: true),
              kind: .secret, literal: true, autoCorrect: false, autoCapital: false)
        check("secret content wins over number pad", InputFieldTraits(keyboard: .number, content: .secret),
              kind: .secret, literal: true, autoCorrect: false, autoCapital: false)
        check("content type wins over keyboard type", InputFieldTraits(keyboard: .number, content: .email),
              kind: .email, literal: true, autoCorrect: false, autoCapital: false, quickKey: "@")
        check("literal ignores host correction flags",
              InputFieldTraits(keyboard: .url, autocorrectionDisabled: false, autocapitalizationDisabled: false),
              kind: .url, literal: true, autoCorrect: false, autoCapital: false, quickKey: ".vn")

        precondition(InputFieldPolicy.text == InputFieldPolicy.resolve(InputFieldTraits()))
        for kind in [InputFieldKind.email, .url] {
            let keys = InputFieldPolicy(kind: kind, allowsAutoCorrection: false,
                                        allowsAutoCapitalization: false).quickKeys
            precondition(Set(keys).count == keys.count, "duplicate quick key for \(kind)")
            precondition(keys.allSatisfy { !$0.isEmpty && !$0.contains(" ") })
        }
        print("PASS Input field policy: text, email, URL, number and secret fields")
    }
}
