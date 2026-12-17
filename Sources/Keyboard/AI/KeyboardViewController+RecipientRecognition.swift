import UIKit
import AudioToolbox
import Vision

extension KeyboardViewController {
    /// Fraction of the screenshot height, from the top, passed to OCR. It must
    /// cover PersonaStore.headerCandidates' midY >= 0.66 window plus margin.
    static let screenshotHeaderBand: CGFloat = 0.38

    /// A keyboard extension cannot read Zalo/Messenger's chat title.
    /// This opt-in workflow looks ONLY at an image the user explicitly copied
    /// into the system clipboard, never at host app UI or conversation text.
    func recognizeRecipientFromCopiedScreenshot() {
        guard !isRequestRunning else { return }
        guard hasFullAccess else {
            showStatus("Cần Full Access để đọc ảnh được bạn sao chép")
            return
        }
        // Keyboard extensions have a small memory budget. Decode the clipboard
        // image inside an autorelease pool and keep only a downscaled crop of
        // the header band: PersonaStore.headerCandidates only accepts text
        // whose Vision midY is >= 0.66, so the lower part is never needed.
        let headerBand = Self.screenshotHeaderBand
        var tooSmall = false
        let header: CGImage? = autoreleasepool {
            guard let picture = UIPasteboard.general.image else { return nil }
            let bound = max(picture.size.width, picture.size.height)
            let factor = min(1, 1100 / max(1, bound))
            let target = CGSize(width: picture.size.width * factor,
                                height: picture.size.height * factor)
            guard target.width >= 100, target.height >= 100 else {
                tooSmall = true
                return nil
            }
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let crop = CGSize(width: target.width,
                              height: (target.height * headerBand).rounded(.up))
            // Drawing the full-size picture at the origin of a shorter canvas
            // keeps only its top band.
            return UIGraphicsImageRenderer(size: crop, format: format).image { _ in
                picture.draw(in: CGRect(origin: .zero, size: target))
            }.cgImage
        }
        guard let header else {
            showStatus(tooSmall
                ? "Ảnh quá nhỏ để đọc tiêu đề"
                : "Chưa có ảnh trong bộ nhớ Dán. Sao chép ảnh chụp Zalo rồi thử lại.")
            return
        }
        // Never retain or upload the screenshot; process only a temporary,
        // downscaled image to minimize keyboard extension memory pressure.
        isRequestRunning = true
        showStatus("Đang đọc tiêu đề ảnh đã sao chép…")
        let ticket = UUID()
        requestID = ticket
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let found: PersonaStore.ScreenshotMatch? = autoreleasepool {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.recognitionLanguages = ["vi-VN", "en-US"]
                request.usesLanguageCorrection = false
                do {
                    try VNImageRequestHandler(cgImage: header, options: [:])
                        .perform([request])
                    let boxes = (request.results ?? []).compactMap { observation
                        -> PersonaStore.ScreenshotTextBox? in
                        guard let label = observation.topCandidates(1).first?.string
                        else { return nil }
                        // Vision uses a bottom-left origin normalised to the
                        // cropped band; map back to full-screenshot coordinates
                        // so the shared header matcher keeps its thresholds.
                        let box = observation.boundingBox
                        return PersonaStore.ScreenshotTextBox(
                            text: label, midX: Double(box.midX),
                            midY: Double(1 - headerBand + box.midY * headerBand))
                    }
                    return PersonaStore.matchScreenshotTitle(boxes)
                } catch {
                    return nil
                }
            }
            DispatchQueue.main.async {
                guard let self, self.requestID == ticket else { return }
                self.isRequestRunning = false
                guard let found else {
                    self.showStatus("Không khớp tên ở tiêu đề ảnh. Dùng ViePN → AI & API để chọn hồ sơ.")
                    return
                }
                guard let person = found.uniqueMatch else {
                    self.showStatus("Có nhiều hồ sơ trùng tên: " + found.recognizedTitle
                        + ". Giữ nút AI → Hồ sơ người nhận để chọn.")
                    return
                }
                guard PersonaStore.automaticNameMatch else {
                    self.showStatus("Đã thấy " + person.name
                        + ". Bật Tự khớp tên hoặc chọn trong menu Hồ sơ.")
                    return
                }
                PersonaStore.select(person.id)
                self.installWritingActions()
                self.refreshIdleActions()
                self.refreshProfileIndicator()
                self.showStatus("Đã nhận diện theo ảnh sao chép: " + person.name)
            }
        }
    }

    /// Show the effective persona in the toolbar, not only in an invisible
    /// App Group preference. This helps catch a stale profile before AI reply.
    func refreshProfileIndicator() {
        guard let button = toolbarButtons[.ai] else { return }
        let person = PersonaStore.active
        button.setPersonaIndicator(person != nil)
        button.accessibilityLabel = person.map { "AI, hồ sơ đang chọn: " + $0.name } ?? "AI, chưa chọn hồ sơ người nhận"
        button.accessibilityValue = person?.name
        // Keep a stable one-line title. The small dot indicates an active profile.
    }
}
