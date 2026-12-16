import Foundation
@testable import Litext
import Testing

private final class ValueAttachment: TextLabel.Attachment {
    nonisolated let value: Int

    init(value: Int) {
        self.value = value
        super.init()
        size = CGSize(width: 20, height: 16)
    }

    override nonisolated func isEqual(_ object: Any?) -> Bool {
        (object as? ValueAttachment)?.value == value
    }

    override nonisolated var hash: Int {
        value.hashValue
    }
}

@MainActor
@Test(arguments: [1, 2])
func `adjacent attachments keep separate regions`(secondValue: Int) {
    let first = ValueAttachment(value: 1)
    let second = ValueAttachment(value: secondValue)
    let text = NSMutableAttributedString(attributedString: first.attributedString())
    text.append(second.attributedString())

    let layout = TextLabel.Layout(attributedString: text)
    layout.containerSize = CGSize(width: 200, height: 80)
    layout.updateHighlightRegions()

    let regions = layout.highlightRegions.sorted { $0.stringRange.location < $1.stringRange.location }
    #expect(regions.map(\.stringRange) == [NSRange(location: 0, length: 1), NSRange(location: 1, length: 1)])
    // CoreText may share equal attribute values between runs.
    if first != second {
        #expect(regions.first?.attributes[.litextAttachment] as? ValueAttachment === first)
        #expect(regions.last?.attributes[.litextAttachment] as? ValueAttachment === second)
    }
}

@MainActor
@Test func `plain attachment attributes compare by identity through NSObject`() throws {
    let first = TextLabel.Attachment()
    let second = TextLabel.Attachment()
    func text(_ attachment: TextLabel.Attachment) -> NSAttributedString {
        NSAttributedString(string: "x", attributes: [.litextAttachment: attachment])
    }
    let original = text(first)
    let value = try #require(original.attribute(.litextAttachment, at: 0, effectiveRange: nil))
    #expect(type(of: value) is NSObject.Type)
    #expect(original.isEqual(to: text(first)))
    #expect(!original.isEqual(to: text(second)))
}
