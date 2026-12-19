import UIKit

/// Adapts the keyboard to the focused host field: email, URL, number and
/// secret fields receive keys exactly as typed (no Telex/VNI, correction,
/// snippets or learning) and email/URL fields get one-tap quick keys.
extension KeyboardViewController {
    /// UITextInputTraits members are optional protocol requirements, so each
    /// one may be missing; missing traits mean an ordinary text field.
    func currentInputFieldTraits() -> InputFieldTraits {
        let proxy = textDocumentProxy
        var traits = InputFieldTraits()
        switch proxy.keyboardType ?? .default {
        case .emailAddress: traits.keyboard = .email
        case .URL: traits.keyboard = .url
        case .numberPad, .decimalPad, .asciiCapableNumberPad, .phonePad, .numbersAndPunctuation:
            traits.keyboard = .number
        case .webSearch: traits.keyboard = .webSearch
        default: traits.keyboard = .text
        }
        let content: UITextContentType? = proxy.textContentType ?? nil
        if let content {
            switch content {
            case .emailAddress: traits.content = .email
            case .URL: traits.content = .url
            case .username: traits.content = .username
            case .telephoneNumber: traits.content = .number
            case .password, .newPassword, .oneTimeCode, .creditCardNumber: traits.content = .secret
            default: traits.content = .unspecified
            }
        }
        traits.secureEntry = proxy.isSecureTextEntry ?? false
        traits.autocorrectionDisabled = (proxy.autocorrectionType ?? .default) == .no
        let capitalization = proxy.autocapitalizationType ?? .sentences
        traits.autocapitalizationDisabled = capitalization == UITextAutocapitalizationType.none
        return traits
    }

    /// Re-reads the focused field. Cheap enough for textDidChange: it only
    /// touches the layout when the resulting policy actually changes.
    func refreshInputFieldPolicy(force: Bool = false) {
        let next = InputFieldPolicy.resolve(currentInputFieldTraits())
        guard force || next != fieldPolicy else { return }
        let previous = fieldPolicy
        fieldPolicy = next
        if next.literal {
            // Never carry a half-composed Vietnamese syllable or a pending
            // correction from the previous field into this one.
            resetBilingualComposition()
            resetAutoWord(); autoPreviousWord = nil; autoCorrectionUndo = nil
            pendingGlideWord = nil
            recentWord = ""
        }
        if next.startsWithNumbers != previous.startsWithNumbers || (force && next.startsWithNumbers) {
            isNumbers = next.startsWithNumbers
        }
        if !next.allowsAutoCapitalization && !isShiftLocked {
            isUppercase = false
        } else if previous.literal && !next.literal && autocapitalizeEnabled && !isShiftLocked {
            // Back from an email/URL field to a message: capitalise again
            // at the start of a sentence, as after a space or return.
            let trimmed = (textDocumentProxy.documentContextBeforeInput ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            isUppercase = trimmed.isEmpty || [".", "!", "?"].contains(String(trimmed.suffix(1)))
        }
        updateKeys()
        configureGlideRecognizer()
        rebuildFieldKeys()
        updateCandidates()
    }

    /// Inserts text exactly as given, bypassing every automatic feature.
    func insertLiteral(_ text: String) {
        beginTyping()
        resetBilingualComposition()
        textDocumentProxy.insertText(text)
        knownWordBoundary = true
        recentWord = ""
        if isUppercase && !isShiftLocked {
            isUppercase = false
            updateKeys()
        }
        updateCandidates()
        tactileFeedback()
    }

    /// Shares the fixed-height context slot with the idle and suggestion
    /// strips, so showing it never changes the keyboard height.
    func installFieldKeysBar() {
        fieldKeysScroll.showsHorizontalScrollIndicator = false
        fieldKeysScroll.alwaysBounceHorizontal = true
        fieldKeysScroll.isHidden = true
        fieldKeysScroll.translatesAutoresizingMaskIntoConstraints = false
        contextSlot.addSubview(fieldKeysScroll)
        NSLayoutConstraint.activate([
            fieldKeysScroll.leadingAnchor.constraint(equalTo: contextSlot.leadingAnchor),
            fieldKeysScroll.trailingAnchor.constraint(equalTo: contextSlot.trailingAnchor),
            fieldKeysScroll.topAnchor.constraint(equalTo: contextSlot.topAnchor),
            fieldKeysScroll.bottomAnchor.constraint(equalTo: contextSlot.bottomAnchor)
        ])
        fieldKeysBar.axis = .horizontal
        fieldKeysBar.spacing = 6
        fieldKeysBar.alignment = .center
        fieldKeysBar.distribution = .fill
        fieldKeysBar.translatesAutoresizingMaskIntoConstraints = false
        fieldKeysScroll.addSubview(fieldKeysBar)
        NSLayoutConstraint.activate([
            fieldKeysBar.leadingAnchor.constraint(equalTo: fieldKeysScroll.contentLayoutGuide.leadingAnchor, constant: 4),
            fieldKeysBar.trailingAnchor.constraint(equalTo: fieldKeysScroll.contentLayoutGuide.trailingAnchor, constant: -4),
            fieldKeysBar.topAnchor.constraint(equalTo: fieldKeysScroll.contentLayoutGuide.topAnchor),
            fieldKeysBar.bottomAnchor.constraint(equalTo: fieldKeysScroll.contentLayoutGuide.bottomAnchor),
            fieldKeysBar.heightAnchor.constraint(equalTo: fieldKeysScroll.frameLayoutGuide.heightAnchor)
        ])
    }

    func rebuildFieldKeys() {
        for child in fieldKeysBar.arrangedSubviews {
            fieldKeysBar.removeArrangedSubview(child)
            child.removeFromSuperview()
        }
        let palette = KeyboardThemePalette.resolve(currentTheme)
        for (index, key) in fieldPolicy.quickKeys.enumerated() {
            let chip = UIButton(type: .system)
            chip.tag = index
            chip.setTitle(key, for: .normal)
            SuggestionChipView.style(chip, palette: palette)
            chip.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
            chip.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
            chip.heightAnchor.constraint(equalToConstant: 40).isActive = true
            chip.widthAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
            chip.accessibilityLabel = "Chèn " + key
            chip.addTarget(self, action: #selector(fieldKeyTapped(_:)), for: .touchUpInside)
            fieldKeysBar.addArrangedSubview(chip)
        }
        updateContextVisibility()
    }

    @objc func fieldKeyTapped(_ sender: UIButton) {
        guard fieldPolicy.quickKeys.indices.contains(sender.tag) else { return }
        insertLiteral(fieldPolicy.quickKeys[sender.tag])
    }
}
