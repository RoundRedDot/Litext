import Foundation
@testable import Litext
import Testing

private final class ValueAttachment: TextLabel.Attachment, Hashable {
    nonisolated let value: Int

    init(value: Int) {
        self.value = value
        super.init()
        size = CGSize(width: 20, height: 16)
    }

    nonisolated static func == (lhs: ValueAttachment, rhs: ValueAttachment) -> Bool {
        lhs.value == rhs.value
    }

    nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(value)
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
